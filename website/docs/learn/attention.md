---
title: "Attention from first principles"
description: "Compute scaled dot-product attention by hand, mask future positions so that their weights are exactly zero, check the causal property with a test, and see the ready attention module."
level: "advanced"
---

# Attention from first principles

Attention lets each position of a sequence read from the other positions. For each position, it computes how much to attend to each other position, then returns the weighted average of their values. A causal mask stops a position from reading the positions after it, which is what a language model needs when it predicts the next token. This tutorial builds attention from its formula, checks the causal property, and then points to the ready module in the [neural network unit](../api/nn/).

## The mathematics

Let the sequence have `L` positions, each with a vector of width `d`. Stack the vectors into a matrix `X` with `L` rows. Three learned projections give queries `Q`, keys `K`, and values `V`. Scaled dot-product attention is

```text
weights = softmax(Q K^T / sqrt(d))
output  = weights V
```

The entry `(Q K^T)_ij` is the dot product of query `i` with key `j`, a sum of `d` products. If the entries of `Q` and `K` are independent with variance one, each product has variance one, and the sum of `d` of them has variance `d`. Its standard deviation grows as `sqrt(d)`. Dividing by `sqrt(d)` brings the scores back to variance one, so the softmax stays in a range where it does not saturate.

A causal mask sets the score of each future position to minus infinity before the softmax. The exponential of minus infinity is zero, so the weight is exactly zero. Each row of the weights still sums to one, because the softmax normalizes over the positions that remain.

## The program

The program uses four positions of width eight. It computes the attention weights with the causal mask and prints them. It then replaces the last position with new values and checks two claims: every earlier output is unchanged, and the last output changes.

```pudu
module Attention

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Std.Option as Option
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// One above the diagonal and zero elsewhere: the positions a causal model may not read.
fn future(length: Int) -> Result[Tensor, KitError] {
  let cells = (0..length * length).toArray().map(|at: Int| if at % length > at / length { 1.0 } else { 0.0 })

  Tensors.fromValues(&cells, &[length, length], Float64)
}

/// The weights softmax(Q K^T / sqrt(d)) with the future hidden, and the output W V.
fn attend(q: &Tensor, k: &Tensor, v: &Tensor) -> Result[(Tensor, Tensor), KitError] {
  let root = Option.unwrapOr(F.sqrt(F.fromInt(q.shape[1])), 1.0)
  let scores = Elementwise.withScalar(Elementwise.Divide, &Linalg.matmulT(q, k)?, root)?
  let hidden = Elementwise.maskedFill(&scores, &future(q.shape[0])?, -1.0 / 0.0)?
  let weights = Linalg.softmax(&hidden, 1)?

  Ok((weights, Linalg.matmul(&weights, v)?))
}

fn rows(tensor: &Tensor) -> Result[(), KitError] {
  for row in 0..tensor.shape[0] { Io.writeLine("  " + Tensors.values(&View.select(tensor, 0, row)?).map(digits).join("  ")) }

  Ok(())
}

fn run() -> Result[Int, KitError] {
  // Four positions of width eight.
  let (_, x) = Create.normal(&Streams.seeded(1), &[4, 8], 0.0, 1.0, Float64)?
  let (weights, output) = attend(&x, &x, &x)?

  Io.writeLine("weights")
  rows(&weights)?

  // Replace the last position. Every earlier output must stay as it was.
  let (_, other) = Create.normal(&Streams.seeded(2), &[4, 8], 0.0, 1.0, Float64)?
  let changed = Tensors.fromValues(&Tensors.values(&x).slice(0, 24).concat(Tensors.values(&other).slice(24, 32)), &[4, 8], Float64)?
  let (_, after) = attend(&changed, &changed, &changed)?
  let earlier = |held: &Tensor| Tensors.values(held).slice(0, 24)
  let last = |held: &Tensor| Tensors.values(held).slice(24, 32)

  Io.writeLine("earlier outputs unchanged: " + (earlier(&output) == earlier(&after)).toText())
  Io.writeLine("last output unchanged:     " + (last(&output) == last(&after)).toText())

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
weights
  1.0000  0.0000  0.0000  0.0000
  0.0326  0.9674  0.0000  0.0000
  0.3897  0.0516  0.5588  0.0000
  0.0011  0.0616  0.0029  0.9345
earlier outputs unchanged: true
last output unchanged:     false
```

## What the output shows

The weights form a lower triangle. Row zero is `1.0000`, `0.0000`, `0.0000`, `0.0000`: the first position can read only itself. To four decimals, row one has weight `0.0326` on position zero and `0.9674` on itself, and zeros after. Each row sums to one, as the normalization requires. Every entry above the diagonal belongs to a masked position and is zero.

The first check prints `true`. Changing the last position leaves the outputs of positions zero to two exactly as they were. That is the causal property: no earlier output depends on a later input.

The second check prints `false`, and that is the correct answer. The last position reads itself, so its output must change when its own value changes. A test that expected this line to be `true` would be wrong.

The program uses the same tensor as queries, keys, and values, so the attention is self-attention. A model normally learns a separate projection for each of the three, and the module described below is built for that.

## Use it in your project

The operations used here are `Linalg.matmulT` for the scores, which multiplies by the transpose of its second argument, `Elementwise.withScalar` for the division, `Elementwise.maskedFill` for the mask, and `Linalg.softmax` along the last axis. The mask in the program is built with a helper that sets one above the diagonal. In a model, use the masks in `Kit.Nn.Attention.Masks`, which decide which keys each query may read.

For a complete layer, use `Kit.Nn.Attention.Attention`. It provides multi-head self-attention, which runs several attentions of smaller width in parallel and joins their outputs, and a pre-norm transformer block built from it. The formula above is what each head computes. `createMasked` takes the kind of mask, so the causal rule checked here is one argument there.

## Exercises

1. Predict the attention weights of row two if the input had only three positions. Use the rule that row `i` has nonzero weights only up to column `i`, and check that each row sums to one.
2. The program divides by `sqrt(8)`, which is about `2.83`. Predict the effect of removing the division on the spread of the scores, using the variance argument in the mathematics.
3. Change the program so that it checks the causal property on position one instead of position three. Predict which outputs must be unchanged and which must change.

## Where to go next

- [Tensors](tensors.md) explains the matrix product and the transposed form used for the scores.
- [Reductions and statistics](statistics.md) explains the softmax and why it subtracts the maximum.
- [Convolution and pooling](convolution.md) combines inputs with a different, fixed pattern of weights.
- [Second derivatives and Newton's method](second-order.md) computes the curvature of a function.
- The [neural network unit](../api/nn/) lists the attention module, its masks, and the transformer block.
