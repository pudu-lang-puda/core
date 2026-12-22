---
title: "Tensors"
description: "Create tensors, combine them elementwise and by matrix product, read them through views, and handle shapes that do not fit."
level: "basic"
---

# Tensors

A tensor is an N-dimensional array of numbers. Each one carries a shape, a dtype, and a device. The [Kit.Tensor](../api/tensor/) unit supplies the storage, the views, and the operations. On this page matrices are written in capitals, vectors in lower case, and the entry of `A` in row `i` and column `j` as `a_ij`.

## Create a tensor

A tensor can be made from data, from a rule, or from a random distribution. The program below shows all three.

```pudu
module TensorCreate

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float32, Float64}
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// Prints a tensor's dtype, shape, and device, then its elements in row-major order.
fn show(name: Str, tensor: &Tensor) {
  Io.writeLine(name + ": " + Tensors.describe(tensor))
  Io.writeLine("  " + Tensors.values(tensor).toText())
}

fn run() -> Result[Int, KitError] {
  // From data, with an explicit shape.
  let x = Tensors.fromValues(&[1.0, 2.0, 3.0, 4.0], &[2, 2], Float64)?

  // From a rule: zeros, the identity matrix, and the half-open range [0, 1) in steps of 0.25.
  let zeros = Create.zeros(&[2, 3], Float32)?
  let identity = Create.eye(2, Float64)?
  let grid = Create.arange(0.0, 1.0, 0.25, Float64)?

  // From a distribution. A stream is a value, so the same seed gives the same sample.
  let (_, noise) = Create.normal(&Streams.seeded(0), &[2, 2], 0.0, 1.0, Float64)?

  show("x", &x)
  show("zeros", &zeros)
  show("identity", &identity)
  show("grid", &grid)
  Io.writeLine("noise: " + Tensors.describe(&noise))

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

```text
x: float64[2, 2] on cpu:0
  [1.0, 2.0, 3.0, 4.0]
zeros: float32[2, 3] on cpu:0
  [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
identity: float64[2, 2] on cpu:0
  [1.0, 0.0, 0.0, 1.0]
grid: float64[4] on cpu:0
  [0.0, 0.25, 0.5, 0.75]
noise: float64[2, 2] on cpu:0
```

`Tensors.describe` prints a tensor as `dtype[shape] on device`. `Tensors.values` returns the elements in row-major order, so the last index changes fastest.

Random numbers come from a stream that is passed in and returned. The package never reads a global generator, so a program that starts from the same seed draws the same sample.

## Shapes and dtypes

A shape is an array of extents, such as `&[2, 3]` for 2 rows and 3 columns. A dtype is a value of `Kit.Core.Types.DType`, such as `Float32` or `Float64`.

When a value is written into a narrower dtype, it is rounded to the nearest number that dtype can represent, with ties going to the even one. By default, host tensors keep those rounded numbers in 64-bit lanes. The dtype therefore fixes the precision of the values and not the memory they occupy. See [Limitations](limitations.md) for the compact storage path.

## Elementwise operations and products

Let `A = [[1, 2], [3, 4]]`, `B = [[5, 6], [7, 8]]`, and `v = [10, 20]`. The program below applies elementwise and matrix operations to them.

```pudu
module TensorOps

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Ops.Elementwise {Add, Multiply}
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor as Tensors

fn run() -> Result[Int, KitError] {
  let a = Tensors.fromValues(&[1.0, 2.0, 3.0, 4.0], &[2, 2], Float64)?
  let b = Tensors.fromValues(&[5.0, 6.0, 7.0, 8.0], &[2, 2], Float64)?
  let v = Tensors.fromValues(&[10.0, 20.0], &[2], Float64)?

  // Elementwise: (A + B)_ij = a_ij + b_ij and (A * B)_ij = a_ij b_ij.
  let sum = Elementwise.binary(Add, &a, &b)?
  let hadamard = Elementwise.binary(Multiply, &a, &b)?

  // Broadcasting: v is added to every row of A.
  let shifted = Elementwise.binary(Add, &a, &v)?

  // Matrix products: (A B)_ij = sum_k a_ik b_kj and (A v)_i = sum_k a_ik v_k.
  let matrix = Linalg.matmul(&a, &b)?
  let vector = Linalg.matmul(&a, &v)?

  Io.writeLine("A + B    " + Tensors.values(&sum).toText())
  Io.writeLine("A * B    " + Tensors.values(&hadamard).toText())
  Io.writeLine("A + v    " + Tensors.values(&shifted).toText())
  Io.writeLine("A B      " + Tensors.values(&matrix).toText())
  Io.writeLine("A v      " + Tensors.values(&vector).toText())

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

```text
A + B    [6.0, 8.0, 10.0, 12.0]
A * B    [5.0, 12.0, 21.0, 32.0]
A + v    [11.0, 22.0, 13.0, 24.0]
A B      [19.0, 22.0, 43.0, 50.0]
A v      [50.0, 110.0]
```

`Elementwise.binary` takes one of `Add`, `Subtract`, `Multiply`, `Divide`, `Maximum`, `Minimum`, or `Power`. When the shapes differ, the smaller operand is broadcast. Its shape is aligned with the other from the last axis, and an axis of extent 1, or a missing axis, is repeated. `Elementwise.withScalar` combines a tensor with a single number. `Linalg.matmul` sums over the last axis of the left operand, and `Linalg.matmulT` computes `A B^T` without forming the transpose.

## Views

A view reads the storage of another tensor through a different shape and different strides. The stride of an axis is the distance in storage between neighboring entries along that axis. The entry `x_ij` of a matrix therefore sits at `offset + i * strides[0] + j * strides[1]`.

```pudu
module TensorViews

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// Prints a view with the strides it reads the shared storage by.
fn show(name: Str, view: &Tensor) { Io.writeLine(name + " shape " + view.shape.toText() + " strides " + view.strides.toText() + " values " + Tensors.values(view).toText()) }

fn run() -> Result[Int, KitError] {
  // X = [[1, 2, 3], [4, 5, 6]]
  let x = Tensors.fromValues(&[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], &[2, 3], Float64)?

  show("X       ", &x)
  show("X^T     ", &View.transpose(&x, 0, 1)?)
  show("X[1]    ", &View.select(&x, 0, 1)?)
  show("X[:, :2]", &View.slice(&x, 1, 0, 2, 1)?)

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

```text
X        shape [2, 3] strides [3, 1] values [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
X^T      shape [3, 2] strides [1, 3] values [1.0, 4.0, 2.0, 5.0, 3.0, 6.0]
X[1]     shape [3] strides [1] values [4.0, 5.0, 6.0]
X[:, :2] shape [2, 2] strides [3, 1] values [1.0, 2.0, 4.0, 5.0]
```

Transposing swaps the two strides and moves no data. Selecting a row removes its axis, and slicing keeps the axis with a smaller extent.

## Shapes that do not fit

An operation that is not defined for its operands returns an error that names their shapes.

```pudu
module ShapeError

import Std.Io as Io
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Linalg as Linalg

fn main() -> Int {
  let Ok(a) = Create.ones(&[2, 3], Float64) else { return 1 }

  // A A is not defined for a 2 x 3 matrix: the inner dimensions differ.
  match Linalg.matmul(&a, &a) {
    case Ok(_) => 1
    case Err(problem) => {
      Io.writeLine(problem.message)
      0
    }
  }
}
```

```text
cannot multiply [2, 3] by [2, 3]
```

The error is a `KitError`, a record with a `kind` to match on and a `message` to read.

## Where to go next

Continue with [Differentiation](differentiation.md) to compute gradients of these operations. The complete list of tensor operations is in [Kit.Tensor](../api/tensor/).
