---
title: "Quantized weights"
description: "Store weights as small integer codes with a scale for each group of values, compare an 8-bit symmetric scheme with two 4-bit schemes, and compute the storage ratio of each."
level: "advanced"
---

# Quantized weights

Quantization stores a weight with fewer bits. A float32 weight takes four bytes. A quantized weight takes one byte, or half a byte, and a scale shared by a group of weights turns the code back into a number. The saving in memory is large, and the cost is an error in every weight. This tutorial shows how the error and the saving depend on the scheme, using the codec in the [quantization unit](../api/quantization/).

## The mathematics

Weights are split into groups, here of size thirty-two. Each group has one scale `s`. In the symmetric 8-bit scheme, the codes are integers from minus 127 to 127, and a value `x` is stored as the code `q` nearest to `x / s`. The scale is set so that the largest value of the group maps to the largest code:

```text
s = max |x| / 127
x_hat = q s
```

Rounding to the nearest code means each value is at most half a step from its code, so the error of each value is at most `s / 2`.

The affine 4-bit scheme stores codes from zero to fifteen, with a scale and a zero point for each group. The NF4 scheme also has sixteen codes, but they are not evenly spaced. Its levels are placed at the quantiles of a normal distribution, which suits weights that are roughly normal.

The storage ratio compares the bits of the original tensor with the bits of the packed one. For int8 with groups of thirty-two and a float32 scale per group, each value takes eight bits, and each group also takes one scale of thirty-two bits. The ratio is

```text
(32 values * 4 bytes) / (32 bytes + 4 bytes) = 128 / 36 = 3.5556
```

For a 4-bit scheme with the same scale, each value takes four bits, and the ratio is `128 / (16 + 4) = 6.4`.

## The program

The program draws a weight matrix of sixty-four rows and one hundred and twenty-eight columns from a normal distribution with standard deviation `0.02`, and a batch of four inputs. It quantizes the weights with each of the three schemes, dequantizes them, and reports three numbers for each: the relative error of the weights, the relative error of the output of a matrix product with the inputs, and the storage ratio.

```pudu
module Quantized

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float32}
import Kit.Quantization.Engine.Codec as Codec
import Kit.Quantization.Schemes.Types {Affine4Bit, Int8Symmetric, Nf4, QuantConfig, QuantKind}
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Decomp as Decomp
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// The size of a - b relative to a, in the Euclidean norm.
fn relative(a: &Tensor, b: &Tensor) -> Result[Float64, KitError] { Ok(Decomp.norm(&Elementwise.binary(Elementwise.Subtract, a, b)?, Decomp.L2)? / Decomp.norm(a, Decomp.L2)?) }

fn run() -> Result[Int, KitError] {
  // Weights spread as those of a trained layer often are, and one batch of inputs.
  let (stream, weight) = Create.normal(&Streams.seeded(0), &[64, 128], 0.0, 0.02, Float32)?
  let (_, input) = Create.normal(&stream, &[4, 128], 0.0, 1.0, Float32)?
  let exact = Linalg.matmulT(&input, &weight)?

  let schemes: Array[(Str, QuantKind)] = [("int8   ", Int8Symmetric), ("affine4", Affine4Bit), ("nf4    ", Nf4)]

  for (name, kind) in schemes {
    let packed = Codec.quantize(&weight, QuantConfig{kind: kind, groupSize: 32, doubleQuant: false})?
    let restored = Codec.dequantize(&packed)?
    let output = Linalg.matmulT(&input, &restored)?

    Io.writeLine(name + "  weight error " + digits(relative(&weight, &restored)?) + "  output error " + digits(relative(&exact, &output)?) + "  ratio " + digits(Codec.compressionRatio(&packed)))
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
int8     weight error 0.0054  output error 0.0055  ratio 3.5556
affine4  weight error 0.0786  output error 0.0803  ratio 6.4000
nf4      weight error 0.0873  output error 0.0855  ratio 6.4000
```

## What the output shows

The printed ratio for the 8-bit scheme is `3.5556`, which is the value the formula gives. The ratios for the two 4-bit schemes are `6.4`, which is also the formula's value. The storage ratio depends only on the bit counts and the group size, not on the data. It counts the codes and the scales as they would be packed in a file. The tensor in memory keeps its codes as integers, so it does not shrink by that ratio while a program runs.

The table above prints the two errors for each scheme. Read the table for the comparison: the relative errors of the 4-bit schemes are several times the error of the 8-bit scheme, both for the weights and for the output. The 8-bit scheme therefore keeps the most accuracy for the least saving. The 4-bit schemes need little more than half of its bytes, at a cost in accuracy that the table shows. Which trade-off is right depends on how sensitive the model is, and that is a question for a held-out sample, not for the storage ratio alone.

## Use it in your project

Quantize a tensor with `Codec.quantize`, passing a `QuantConfig` record with the scheme, the group size, and the double-quantization flag. Dequantize with `Codec.dequantize`, which checks that the codes and scales fill the shape. Read the storage ratio with `Codec.compressionRatio`. For a matrix product with quantized weights, use `Codec.quantizedMatmul`. A low-rank adapter on a quantized base is described in [low-rank adapters](low-rank-adapters.md).

Test a quantized model on held-out data before you deploy it. A small weight error can still change a prediction near a decision boundary.

## Exercises

1. Predict the storage ratio of an 8-bit scheme with groups of sixty-four values and a float32 scale. Use the formula with the group size changed.
2. Predict the storage ratio of the 4-bit scheme if the scale were stored as a 16-bit value instead of 32 bits. Compute the new ratio from the formula.
3. Using the error bound for the symmetric scheme, explain why a group whose largest value is `1.27` has a scale of `0.01`, and what the largest error of any value in that group can be.

## Where to go next

- [Saving and loading weights](saving-models.md) explains how a float weight is stored, for comparison.
- [Low-rank adapters](low-rank-adapters.md) trains a small set of float weights beside a frozen one.
- [Tensors](tensors.md) explains the dtypes that the dequantized values take.
- [Precision and dtypes](precision.md) explains the bits of the floating dtypes that the quantized values are compared with.
- The [quantization unit](../api/quantization/) lists the schemes and the codec functions.
