---
title: "Reductions and statistics"
description: "Reduce a tensor along one axis, keep the reduced axis when needed, broadcast a mean back over the rows, and compute a covariance matrix and a softmax that stays finite."
level: "basic"
---

# Reductions and statistics

A reduction combines many numbers into fewer numbers. A sum over the rows of a table gives one total for each column. A mean divides that total by the number of rows. Most statistics are reductions followed by a little arithmetic. This tutorial shows the reductions in [Kit.Tensor](../api/tensor/) and two results built from them: a covariance matrix and a softmax.

## The mathematics

Take a table `X` with `n` rows and `d` columns. Let `x_ij` be the entry in row `i` and column `j`. The mean of column `j` is

```text
m_j = (x_1j + x_2j + ... + x_nj) / n
```

The centred table subtracts each column mean from every row. The covariance matrix of the columns is

```text
C = (X - m)^T (X - m) / (n - 1)
```

Here `m` is the row of column means, and the subtraction gives every row the same `m`. The entry `c_jk` measures how columns `j` and `k` move together. The correlation of two columns divides their covariance by the product of their standard deviations.

The softmax of a row of scores `z` is

```text
softmax(z)_i = exp(z_i) / (exp(z_1) + ... + exp(z_d))
```

For large scores the exponentials overflow. Subtracting the largest score `M` from every score changes neither the top nor the bottom of the quotient, because `exp(z_i - M) / sum_j exp(z_j - M)` equals the original value. In the stable form every exponent is zero or less, so no term is above one.

## The program

The first program builds a table of four samples and two features. It reduces along the sample axis, centres the table, and forms the covariance matrix. The second program applies the softmax to two rows, one with ordinary scores and one with scores near one thousand.

```pudu
module ColumnStatistics

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Ops.Reduce as Reduce
import Kit.Tensor.Ops.Stats as Stats
import Kit.Tensor.Storage.Tensor as Tensors

fn run() -> Result[Int, KitError] {
  // Four samples in rows, two features in columns.
  let x = Tensors.fromValues(&[1.0, 10.0, 2.0, 30.0, 3.0, 20.0, 4.0, 40.0], &[4, 2], Float64)?

  // Reducing along axis 0 leaves one number for each column.
  let mean = Reduce.along(Reduce.Mean, &x, 0, false)?
  let largest = Reduce.along(Reduce.Max, &x, 0, false)?

  // Subtracting the mean broadcasts it over the rows.
  let centered = Elementwise.binary(Elementwise.Subtract, &x, &mean)?

  // The covariance matrix (X - m)^T (X - m) / (n - 1).
  let scatter = Linalg.matmul(&View.transpose(&centered, 0, 1)?, &centered)?
  let covariance = Elementwise.withScalar(Elementwise.Divide, &scatter, 3.0)?

  Io.writeLine("mean        " + Tensors.values(&mean).toText())
  Io.writeLine("largest     " + Tensors.values(&largest).toText())
  Io.writeLine("sum         " + Tensors.item(&Reduce.all(Reduce.Sum, &x)?)?.toText())
  Io.writeLine("covariance  " + Tensors.values(&covariance).toText())
  Io.writeLine("correlation " + Stats.correlation(&View.select(&x, 1, 0)?, &View.select(&x, 1, 1)?)?.toText())
  Io.writeLine("argmax      " + Tensors.values(&Reduce.argmax(&x, 0, false)?).toText())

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
mean        [2.5, 25.0]
largest     [4.0, 40.0]
sum         110.0
covariance  [1.6666666666666667, 13.333333333333334, 13.333333333333334, 166.66666666666666]
correlation 0.7999999999999999
argmax      [3.0, 3.0]
```

```pudu
module Softmax

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Ops.Reduce as Reduce
import Kit.Tensor.Storage.Tensor as Tensors

fn run() -> Result[Int, KitError] {
  let scores = Tensors.fromValues(&[1.0, 2.0, 3.0, 1000.0, 1000.0, 1000.0], &[2, 3], Float64)?

  // The definition, exp(x_i) / sum_j exp(x_j), overflows in the second row.
  let powers = Elementwise.unary(Elementwise.Exp, &scores)?
  let direct = Elementwise.binary(Elementwise.Divide, &powers, &Reduce.along(Reduce.Sum, &powers, 1, true)?)?

  // The kernel subtracts the largest score of each row first, which changes nothing in the quotient.
  let stable = Linalg.softmax(&scores, 1)?

  Io.writeLine("direct " + Tensors.values(&direct).toText())
  Io.writeLine("stable " + Tensors.values(&stable).toText())
  Io.writeLine("sums   " + Tensors.values(&Reduce.along(Reduce.Sum, &stable, 1, false)?).toText())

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
direct [9.003057317038046e-2, 0.24472847105479767, 0.6652409557748219, NaN, NaN, NaN]
stable [9.003057317038045e-2, 0.2447284710547976, 0.6652409557748218, 0.3333333333333333, 0.3333333333333333, 0.3333333333333333]
sums   [0.9999999999999998, 1.0]
```

## What the output shows

The first output line gives the column means, `2.5` and `25.0`. The second gives the column maxima, `4.0` and `40.0`. Both reductions were made with `Reduce.along` on axis `0`, and the flag `false` removed that axis from the result. The mean then has shape `[2]`, and subtracting it from a table of shape `[4, 2]` is a broadcast: shapes are matched from the last axis, so the same row of means is applied to every row. Passing `true` keeps the axis with size one. The direct softmax needs that, because its sums belong to rows and must have shape `[2, 1]` to divide them.

The covariance printed is the flat list of the two by two matrix. Its diagonal holds the variance of each column, and its off-diagonal entry is the shared covariance. The correlation near `0.8` comes from the same numbers. The argmax line shows row index `3`, the last sample, as the largest value in both columns.

The softmax output shows the difference the subtraction makes. The first row of direct values is finite. The second row is `NaN`. The exponential of `1000` overflows to infinity, and infinity divided by infinity is not a number. The stable kernel returns `0.3333333333333333` for each of the three equal scores of the second row, which is the correct answer. The row sums print as `0.9999999999999998` and `1.0`. The first differs from one only by rounding in the last digit.

## Use it in your project

The reductions live in `Kit.Tensor.Ops.Reduce`. `Reduce.along` takes a reduction kind, a tensor, an axis, and the keep flag. `Reduce.all` reduces every element. `Reduce.argmax` returns positions instead of values. Broadcasting is done by `Kit.Tensor.Ops.Elementwise`, and the matrix product that forms the covariance is in `Kit.Tensor.Ops.Linalg`. The softmax used in the second program is `Linalg.softmax`, which subtracts the maximum for you. You should call it instead of composing `exp` and a sum, because the composed form gives `NaN` for large scores, as the output shows.

For a sample covariance, divide by `n - 1`. For a population covariance, divide by `n`. The program uses the first, and it is the usual choice when the rows are a sample from a larger population.

## Exercises

1. Change the last value of the table, `40.0`, to `0.0` and predict the new largest value of the second column. Run the program to check.
2. Replace the reduction kind `Mean` with `Sum` on the same table and predict the new column means. Explain why the centred table would then not be centred.
3. Apply `Linalg.softmax` to the row `[0.0, 0.0]` and predict the result before running anything. Explain the answer from the subtraction of the maximum.

## Where to go next

- [Tensors](tensors.md) covers the shapes, views, and element operations that these reductions use.
- [Random numbers](random-numbers.md) draws the samples that later tutorials reduce.
- [Linear systems and least squares](linear-systems.md) uses the same matrix product to fit a line.
- The [tensor unit](../api/tensor/) lists every reduction and layout operation.
- The [random unit](../api/random/) describes the streams that produce the sample.
