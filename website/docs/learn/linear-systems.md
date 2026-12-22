---
title: "Linear systems and least squares"
description: "Solve a square system, read its determinant, fit a line by least squares through a QR factorization, and find the eigenvalues of a symmetric matrix."
level: "basic"
---

# Linear systems and least squares

A linear system asks for numbers that satisfy several equations at once. Many problems reduce to one: a fit of a model to data, the equilibrium of a network of springs, the step of an optimizer. This tutorial solves three such problems with the decompositions in [Kit.Tensor](../api/tensor/). The first is a square system with one answer. The second is an overdetermined system, with more equations than unknowns, which is solved in the least-squares sense. The third is an eigenvalue problem.

## The mathematics

A square system `A x = b` has a unique solution when the determinant of `A` is not zero. For two equations,

```text
4 x + y = 1
x + 3 y = 2
```

the determinant is `4 * 3 - 1 * 1 = 11`, and the solution is `x = 1/11` and `y = 7/11`.

When there are more equations than unknowns, there is in general no exact solution. The least-squares solution is the vector `c` that makes the squared distance `||D c - y||^2` as small as possible. The columns of `D` are the features, and `y` holds the observations.

One way to find `c` is the normal equations `D^T D c = D^T y`. A safer way uses a QR factorization `D = Q R`, where `Q` has orthonormal columns and `R` is triangular. Then the solution satisfies

```text
R c = Q^T y
```

`R` is square, so this is a system like the first one. The reason to prefer it is the condition number. Forming `D^T D` squares the condition number of `D`, so small errors in the data grow faster in the normal equations.

For a symmetric matrix `S`, the eigenvalues are the numbers `w` for which `S v = w v` has a nonzero vector `v`. A symmetric matrix has real eigenvalues and orthogonal eigenvectors, so `S = V diag(w) V^T`.

## The program

The program solves the two by two system above and prints its determinant. It then fits a line `c_0 + c_1 t` to four points, `(0, 1)`, `(1, 3)`, `(2, 4)`, and `(3, 8)`, using the QR route. Last, it finds the eigenvalues of the matrix with two on the diagonal and one off it.

```pudu
module LeastSquares

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Ops.Decomp as Decomp
import Kit.Tensor.Ops.Eigen as Eigen
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

fn shown(tensor: &Tensor) -> Str { Tensors.values(tensor).map(digits).join("  ") }

fn run() -> Result[Int, KitError] {
  // A square system A x = b.
  let a = Tensors.fromValues(&[4.0, 1.0, 1.0, 3.0], &[2, 2], Float64)?
  let b = Tensors.fromValues(&[1.0, 2.0], &[2, 1], Float64)?

  Io.writeLine("det A = " + digits(Decomp.det(&a)?))
  Io.writeLine("x     = " + shown(&Decomp.solve(&a, &b)?))

  // Four points and a line: more equations than unknowns. The columns of D are 1 and t.
  let d = Tensors.fromValues(&[1.0, 0.0, 1.0, 1.0, 1.0, 2.0, 1.0, 3.0], &[4, 2], Float64)?
  let y = Tensors.fromValues(&[1.0, 3.0, 4.0, 8.0], &[4, 1], Float64)?

  // With D = Q R, the least-squares solution satisfies R c = Q^T y.
  let factor = Decomp.qr(&d)?
  let c = Decomp.solve(&factor.r, &Linalg.matmul(&View.transpose(&factor.q, 0, 1)?, &y)?)?

  Io.writeLine("line  = " + shown(&c))

  // A symmetric matrix is V diag(w) V^T.
  let spectrum = Eigen.eigh(&Tensors.fromValues(&[2.0, 1.0, 1.0, 2.0], &[2, 2], Float64)?)?

  Io.writeLine("eigenvalues of [[2, 1], [1, 2]] = " + shown(&spectrum.values))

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
det A = 11.0000
x     = 0.0909  0.6364
line  = 0.7000  2.2000
eigenvalues of [[2, 1], [1, 2]] = 1.0000  3.0000
```

## What the output shows

The determinant prints as `11.0000`, which matches the arithmetic. The solution line prints `0.0909` and `0.6364`. These are `1/11` and `7/11` to four decimals. Substituting them back into the two equations gives the right-hand sides, which is the check to make after any solve.

The line fit prints intercept `0.7000` and slope `2.2000`. These are the least-squares values for the four points. The program computes them through `D = Q R`, forms `Q^T y`, and solves `R c`, which is the route the text recommends for a fit.

The eigenvalues of `[[2, 1], [1, 2]]` are `1` and `3`. The eigenvalues of a symmetric matrix are real and are returned in ascending order here.

## Use it in your project

`Kit.Tensor.Ops.Decomp` holds the solves and factorizations. `Decomp.det` gives the determinant, and `Decomp.solve` solves a square system. `Decomp.qr` returns the factors `q` and `r` as fields of a record. `Kit.Tensor.Ops.Eigen.eigh` returns the eigenvalues and eigenvectors of a symmetric matrix. Use `solve` for a square system, and use the QR route for a fit. Do not compute an inverse to solve a system. The solve takes the right-hand side directly.

Check the result of any solve by multiplying back. For the fit, check that the residual `D c - y` is small, and that it is orthogonal to the columns of `D` to within rounding.

## Exercises

1. Substitute the printed solution `x = 0.0909` and `y = 0.6364` into both equations, and check that each left side is close to its right side.
2. Use the output to check that the product of the two eigenvalues of `[[2, 1], [1, 2]]` equals its determinant, which is `2 * 2 - 1 * 1 = 3`.
3. Using the determinant of `A`, explain why the system would have no unique solution if the determinant were zero.

## Where to go next

- [Tensors](tensors.md) shows the matrix product and the shapes that these solves use.
- [Reductions and statistics](statistics.md) computes the covariance matrix that a principal component analysis decomposes.
- [Precision and dtypes](precision.md) explains why the result of a solve depends on the dtype.
- [Choosing a model by cross-validation](model-selection.md) fits ridge regression, a penalized form of this least-squares problem.
- The [linear algebra part of the tensor unit](../api/tensor/) lists every decomposition.
- The [classical unit](../api/classical/) builds linear models on top of these solves.
