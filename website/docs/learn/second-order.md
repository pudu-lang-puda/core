---
title: "Second derivatives and Newton's method"
description: "Build the Hessian of a function by differentiating its gradient, compute a Hessian-vector product without forming the full matrix, and follow Newton's method on the Rosenbrock function."
level: "advanced"
---

# Second derivatives and Newton's method

The gradient gives the slope of a function. The Hessian gives its curvature: the matrix of second derivatives, whose entry in row `i` and column `j` measures how the slope in direction `i` changes as the point moves in direction `j`. Newton's method uses the curvature to choose a step, so each step is informed by the shape of the function, not only its slope. This tutorial computes the Hessian of a classical test function with the higher-order tools in the [autograd unit](../api/autograd/), then runs Newton's method on it.

## The mathematics

Take the Rosenbrock function

```text
f(x, y) = (1 - x)^2 + 100 (y - x^2)^2
```

It has its minimum at `(1, 1)`, where `f` is zero. The valley that leads to the minimum is curved and narrow, which makes it a hard test for simple methods.

The Hessian is the matrix `H` with entries `H_ij = d^2 f / d x_i d x_j`. It is found by differentiating the gradient. Its product with a vector `v`, written `H v`, can be computed by differentiating the gradient in the direction `v`. This is a Hessian-vector product, and it needs no matrix to be stored.

Newton's method solves `H d = g` for the step `d`, where `g` is the gradient, and moves to `p - d`. Near a minimum with a positive definite Hessian, the error falls at each step roughly as the square of the error before it. Far from the minimum the method can overshoot, because it assumes the function is a quadratic bowl. A safeguard such as a line search is then needed. This program does not use one.

## The program

The program defines the Rosenbrock function on a tape, so that its derivatives can be taken. It prints the Hessian at the start point `(-1.2, 1)`, then the product of that Hessian with the vector `(1, 0)`. It then runs seven steps of Newton's method, printing at each the point, the size of the gradient, and the distance to the minimum.

```pudu
module Newton

import Std.Fmt as Fmt
import Std.Io as Io
import Kit.Autograd.Engine.HigherOrder as HigherOrder
import Kit.Autograd.Graph.Tape {Tape, Var}
import Kit.Autograd.Ops.Arith as Arith
import Kit.Autograd.Ops.Structure as Structure
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Ops.Decomp as Decomp
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// The Rosenbrock function f(x, y) = (1 - x)^2 + 100 (y - x^2)^2, whose minimum is at (1, 1).
fn rosenbrock(tape: Tape, point: Var) -> Result[(Tape, Var), KitError] {
  let (t1, x) = Structure.gather(&tape, &point, &[0])?
  let (t2, y) = Structure.gather(&t1, &point, &[1])?
  let (t3, square) = Arith.power(&t2, &x, 2.0)?
  let (t4, bend) = Arith.subtract(&t3, &y, &square)?
  let (t5, bendSquared) = Arith.power(&t4, &bend, 2.0)?
  let (t6, valley) = Arith.scale(&t5, &bendSquared, 100.0)?
  let (t7, offset) = Arith.shift(&t6, &x, -1.0)?
  let (t8, offsetSquared) = Arith.power(&t7, &offset, 2.0)?
  let (t9, total) = Arith.add(&t8, &valley, &offsetSquared)?

  Structure.sum(&t9, &total)
}

fn run() -> Result[Int, KitError] {
  let f = |given: (Tape, Var)| rosenbrock(given[0], given[1])
  let one = Tensors.fromValues(&[1.0], &[], Float64)?

  let minimum = Tensors.fromValues(&[1.0, 1.0], &[2], Float64)?

  var point = Tensors.fromValues(&[-1.2, 1.0], &[2], Float64)?

  // The Hessian at the start is [[1330, 480], [480, 200]].
  Io.writeLine("hessian " + Tensors.values(&HigherOrder.hessian(f, &point)?).toText())

  // The product H v needs no Hessian. With v = (1, 0) it is the first column.
  Io.writeLine("H v     " + Tensors.values(&HigherOrder.hvp(f, &point, &Tensors.fromValues(&[1.0, 0.0], &[2], Float64)?)?).toText())

  // Newton's method solves H d = g and moves to p - d.
  for step in 0..7 {
    let gradient = HigherOrder.vjp(f, &point, &one)?
    let hessian = HigherOrder.hessian(f, &point)?
    let direction = Decomp.solve(&hessian, &View.reshape(&gradient, &[2, 1])?)?

    Io.writeLine("step " + step.toText() + "  point  " + Tensors.values(&point).map(digits).join("  ") + "  gradient norm " + digits(Decomp.norm(&gradient, Decomp.L2)?) + "  distance " + Fmt.sprintf("%.10f", &[Decomp.norm(&Elementwise.binary(Elementwise.Subtract, &point, &minimum)?, Decomp.L2)?.toText()]))

    point = Elementwise.binary(Elementwise.Subtract, &point, &View.reshape(&direction, &[2])?)?
  }

  Ok(0)
}

fn main() -> Int {
  match run() {
    case Ok(code) => code
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

Expected output:

```text
hessian [1330.0, 480.0, 480.0, 200.0]
H v     [1330.0, 480.0]
step 0  point  -1.2000  1.0000  gradient norm 232.8677  distance 2.2000000000
step 1  point  -1.1753  1.3807  gradient norm 4.6394  distance 2.2083386975
step 2  point  0.7631  -3.1750  gradient norm 1370.7898  distance 4.1817487075
step 3  point  0.7634  0.5828  gradient norm 0.4731  distance 0.4795838663
step 4  point  1.0000  0.9440  gradient norm 25.0274  distance 0.0559726763
step 5  point  1.0000  1.0000  gradient norm 0.0000  distance 0.0000096248
step 6  point  1.0000  1.0000  gradient norm 0.0000  distance 0.0000000000
```

## What the output shows

The Hessian at the start is printed in row order as `1330`, `480`, `480`, `200`. The matrix is symmetric, as it must be for a smooth function. The product with `(1, 0)` gives `1330`, `480`, which is the first column of the Hessian. That is what a product with the first unit vector must give. `hvp` finds it by differentiating the gradient along `v`, without forming the matrix.

The steps show the behaviour described above. The gradient norm starts at `232.8677`. After step zero the norm is `4.6394`. At step two it jumps to `1370.7898`, because the step moved the point to `(0.7631, -3.1750)`, far from the valley. Newton's method has no line search, so it accepts a step that overshoots. From step three the point returns to the valley, and the norm falls to `0.4731`, then rises to `25.0274` at step four, and is zero at step five, where the point is `(1.0000, 1.0000)` to four decimals.

The last column shows the fast end of the method. From step three the distance falls from about `0.48` to `0.056`, then to about `0.00001`, and at step six it is zero to ten decimals. Once the point is close, each step removes far more of the error than the step before it.

## Use it in your project

The higher-order tools are in `Kit.Autograd.Engine.HigherOrder`. `hessian` returns the full matrix for a function of a tape and a point. `hvp` returns the product of the Hessian with a vector, and `vjp` returns the gradient. Solve the Newton system with `Decomp.solve`, which uses the same solver as the linear systems in [linear systems](linear-systems.md).

For large problems, prefer `hvp` inside an iterative solver, because the full Hessian has one entry for every pair of parameters. Always check the sign and size of each step, and add a line search or a trust region when a step can move the point far away.

## Exercises

1. Using the printed gradient norms, predict whether the norm at step one is smaller than at step zero. Check your answer with the output.
2. The Hessian at the start has the entry `200` in its lower right corner. Explain what this means for the curvature in the direction of `y` alone.
3. Predict the Hessian-vector product with `v = (0, 1)`, using the full Hessian printed in the first output line. It is the second column of that matrix. Check the answer by changing the vector in your copy of the program.

## Where to go next

- [Optimizers and schedules](optimizers.md) uses a rate in place of the curvature.
- [Linear systems and least squares](linear-systems.md) shows the solver that each Newton step uses.
- [Attention from first principles](attention.md) builds the operation at the centre of a transformer.
- [Low-rank adapters](low-rank-adapters.md) fits a small change to a frozen weight.
- The [autograd unit](../api/autograd/) lists the higher-order operations.
