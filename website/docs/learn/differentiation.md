---
title: "Differentiation"
description: "Compute gradients on a tape, differentiate a second time, and check a gradient against central differences."
level: "basic"
---

# Differentiation

The [Kit.Autograd](../api/autograd/) unit computes derivatives by reverse-mode automatic differentiation. A program records its operations on a tape as it runs forward. Walking the tape backward applies the chain rule to each operation in turn. The result is the gradient of one scalar output with respect to every input, at a cost that is a small multiple of the forward pass.

## The gradient of a scalar function

Let `f(x) = x^2 + 3x`. Its derivative is `f'(x) = 2x + 3`, so `f(2) = 10` and `f'(2) = 7`.

```pudu
module ScalarGradient

import Std.Io as Io
import Kit.Autograd.Engine.Backward as Backward
import Kit.Autograd.Graph.Tape as Tape
import Kit.Autograd.Ops.Arith as Arith
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Storage.Tensor as Tensors

/// The value and the derivative of f(x) = x^2 + 3x.
fn valueAndGradient(at: Float64) -> Result[(Float64, Float64), KitError] {
  let (t0, x) = Tape.leaf(&Tape.empty(), Create.scalar(at, Float64))

  // Forward pass: each operation returns the tape with one more entry.
  let (t1, square) = Arith.multiply(&t0, &x, &x)?
  let (t2, linear) = Arith.scale(&t1, &x, 3.0)?
  let (t3, y) = Arith.add(&t2, &square, &linear)?

  // Backward pass: dy/dx by the chain rule, from y back to x.
  let (_, gradients) = Backward.grad(&t3, &y, &[x])?

  Ok((Tensors.item(&y.value)?, Tensors.item(&gradients[0].value)?))
}

fn main() -> Int {
  match valueAndGradient(2.0) {
    case Ok((value, gradient)) => {
      Io.writeLine("f(2)  = " + value.toText())
      Io.writeLine("f'(2) = " + gradient.toText())
      0
    }
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

```text
f(2)  = 10.0
f'(2) = 7.0
```

`Tape.leaf` introduces a variable to differentiate with respect to. `Tape.constant` introduces one that is held fixed. A tape is an ordinary value. Each operation takes one and returns the next, which is why the names run from `t0` to `t3`.

`Backward.grad` returns the gradients of the variables it is given. `Backward.backward` returns the gradients of all of them, keyed by variable.

## Higher derivatives

The operations of the backward pass are recorded on the tape as well, so a gradient can itself be differentiated. For `f(x) = x^3` the derivatives are `f'(x) = 3x^2` and `f''(x) = 6x`. At `x = 3` these equal 27 and 18.

```pudu
module SecondDerivative

import Std.Io as Io
import Kit.Autograd.Engine.Backward as Backward
import Kit.Autograd.Graph.Tape as Tape
import Kit.Autograd.Ops.Arith as Arith
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Storage.Tensor as Tensors

/// The first and second derivatives of f(x) = x^3.
fn derivatives(at: Float64) -> Result[(Float64, Float64), KitError] {
  let (t0, x) = Tape.leaf(&Tape.empty(), Create.scalar(at, Float64))
  let (t1, square) = Arith.multiply(&t0, &x, &x)?
  let (t2, cube) = Arith.multiply(&t1, &square, &x)?

  // The backward pass is recorded too, so its result can be differentiated again.
  let (t3, first) = Backward.grad(&t2, &cube, &[x])?
  let (_, second) = Backward.grad(&t3, &first[0], &[x])?

  Ok((Tensors.item(&first[0].value)?, Tensors.item(&second[0].value)?))
}

fn main() -> Int {
  match derivatives(3.0) {
    case Ok((first, second)) => {
      Io.writeLine("f'(3)  = " + first.toText())
      Io.writeLine("f''(3) = " + second.toText())
      0
    }
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

```text
f'(3)  = 27.0
f''(3) = 18.0
```

`Tape.pause` stops recording where a derivative is not needed, and `Tape.resume` starts recording again. Forward mode with dual numbers is available in `Kit.Autograd.Engine.Forward`.

## Check a gradient

An analytic gradient can be compared with the central difference

```text
df/dx_i  ≈  ( f(x + h e_i) - f(x - h e_i) ) / 2h
```

where `e_i` is the i-th unit vector and `h` is a small step. `Gradcheck.check` evaluates this for every entry of every input. It reports the largest difference, measured relative to the size of the derivative wherever that size is above 1.

```pudu
module GradientCheck

import Std.Io as Io
import Kit.Autograd.Check.Gradcheck as Gradcheck
import Kit.Autograd.Graph.Tape {Tape, Var}
import Kit.Autograd.Ops.Arith as Arith
import Kit.Autograd.Ops.Structure as Structure
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Storage.Tensor as Tensors

/// f(X) = sum_ij x_ij^2, whose gradient is 2X.
fn sumOfSquares(inputs: Gradcheck.Inputs) -> Result[(Tape, Var), KitError] {
  let x = inputs.vars[0]
  let (t1, squares) = Arith.multiply(&inputs.tape, &x, &x)?

  Structure.sum(&t1, &squares)
}

fn check() -> Result[Gradcheck.Verdict, KitError] {
  let x = Tensors.fromValues(&[1.0, -2.0, 3.0, 0.5], &[2, 2], Float64)?

  Gradcheck.check(sumOfSquares, &[x], Gradcheck.STEP, Gradcheck.TOLERANCE)
}

fn main() -> Int {
  match check() {
    case Ok(verdict) => {
      Io.writeLine("entries checked    " + verdict.probes.toText())
      Io.writeLine("largest difference " + verdict.worst.toText())
      Io.writeLine("within tolerance   " + verdict.passed.toText())
      0
    }
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

```text
entries checked    4
largest difference 7.484004527213983e-10
within tolerance   true
```

The default step and tolerance are both `1e-6`. The check evaluates the function twice for each entry, so use it on small inputs, and use it whenever you write an operation of your own.

## Where to go next

Continue with [Training](training.md) to use these gradients with an optimizer. The test suite in [test/Kit/AutogradTest.pudu](https://github.com/pudu-lang-puda/core/blob/main/test/Kit/AutogradTest.pudu) contains many more gradients with known values.
