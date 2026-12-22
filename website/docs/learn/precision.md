---
title: "Precision and dtypes"
description: "Read how many significant bits each floating dtype keeps, see which small differences a dtype can distinguish, observe overflow to infinity, and learn how mixed dtypes are promoted."
level: "basic"
---

# Precision and dtypes

A dtype is the kind of number a tensor stores. This package has several floating dtypes. They differ in how many bits they use for the significand, the digits of the number, and how many bits they use for the exponent, the scale. A narrow dtype takes less memory and can hold fewer distinct values. This tutorial shows what that costs in practice. The dtypes are described in the [tensor unit](../api/tensor/).

## The mathematics

A floating binary number is written as `significand * 2^exponent`. The significand has a fixed number of bits. One of them is implied: a normal number is written with a leading one that is not stored. So the number of significant bits is the number of stored bits plus one.

For the four floating dtypes used here, the significant bits are:

```text
bfloat16   7 stored + 1 implied =  8 bits
float16   10 stored + 1 implied = 11 bits
float32   23 stored + 1 implied = 24 bits
float64   52 stored + 1 implied = 53 bits
```

The numbers just above one are spaced `2^-(bits - 1)` apart, and a result is rounded to the nearest of them. So a value `1 + d` can be told apart from `1` only when `d` is more than half of that spacing. For float16 the spacing is `2^-10`, and for bfloat16 it is `2^-7`.

The largest finite float16 value is `65504`. A result too large to round to it becomes infinity. Mixed operations use the wider of the two dtypes, so a float16 value added to a float32 value gives a float32 result.

## The program

The program rounds one tenth and the number `1 + 2^-10` into each of four dtypes, and prints the result. It then doubles the largest float16 value, and adds a float16 and a float32 value.

```pudu
module Precision

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {BFloat16, DType, Float16, Float32, Float64}
import Kit.Core.Types.DType as Dtypes
import Kit.Tensor.Ops.Elementwise {Add, Subtract}
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Storage.Tensor as Tensors

/// One tenth, and whether 1 + 2^-10 can be told from 1, in `dtype`.
fn describe(dtype: DType) -> Result[(), KitError] {
  let tenth = Tensors.fromValues(&[0.1], &[1], dtype)?
  let one = Tensors.fromValues(&[1.0], &[1], dtype)?
  let step = Tensors.fromValues(&[0.0009765625], &[1], dtype)?
  let gap = Elementwise.binary(Subtract, &Elementwise.binary(Add, &one, &step)?, &one)?

  Io.writeLine(Dtypes.name(dtype) + "  bytes " + Dtypes.bytes(dtype).toText() + "  0.1 is " + Tensors.item(&tenth)?.toText() + "  (1 + 2^-10) - 1 = " + Tensors.item(&gap)?.toText())

  Ok(())
}

fn run() -> Result[Int, KitError] {
  for dtype in [BFloat16, Float16, Float32, Float64] { describe(dtype)? }

  // The largest finite float16 is 65504. Doubling it is out of range.
  let largest = Tensors.fromValues(&[65504.0], &[1], Float16)?

  Io.writeLine("float16 65504 + 65504 = " + Tensors.item(&Elementwise.binary(Add, &largest, &largest)?)?.toText())

  // Mixed operands are computed in the wider dtype.
  let mixed = Elementwise.binary(Add, &largest, &Tensors.fromValues(&[1.0], &[1], Float32)?)?

  Io.writeLine("float16 + float32 is " + Tensors.describe(&mixed) + " = " + Tensors.item(&mixed)?.toText())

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
bfloat16  bytes 2  0.1 is 0.10009765625  (1 + 2^-10) - 1 = 0.0
float16  bytes 2  0.1 is 9.99755859375e-2  (1 + 2^-10) - 1 = 9.765625e-4
float32  bytes 4  0.1 is 0.10000000149011612  (1 + 2^-10) - 1 = 9.765625e-4
float64  bytes 8  0.1 is 0.1  (1 + 2^-10) - 1 = 9.765625e-4
float16 65504 + 65504 = Infinity
float16 + float32 is float32[1] on cpu:0 = 65505.0
```

## What the output shows

Each line for a dtype prints its size in bytes, then the value of `0.1` as that dtype holds it, then the difference `(1 + 2^-10) - 1`. The byte sizes are `2`, `2`, `4`, and `8`. Bfloat16 and float16 are both two bytes, but they divide the same bits differently.

No binary dtype holds one tenth exactly. Float64 prints `0.1` because that is the shortest decimal that names its nearest value. Float32 prints `0.10000000149011612`, and float16 prints `9.99755859375e-2`. Bfloat16 is coarser still and prints `0.10009765625`. Each is the nearest value that dtype can hold.

The difference column shows the significant bits at work. Float16 has eleven significant bits, so `1 + 2^-10` is representable, and the difference comes back as `9.765625e-4`. Bfloat16 has eight, and its spacing above one is `2^-7`, so the same value rounds back to one and the difference is `0.0`. Float32 and float64 both print `9.765625e-4`.

The overflow line shows `65504 + 65504` in float16 printing `Infinity`. The true sum is `131008`, which is beyond the largest float16 value. The promotion line shows the mixed result has the dtype `float32` and the value `65505.0`, so the float16 operand was widened before the addition.

## Use it in your project

Choose the dtype when you create a tensor, with `Tensors.fromValues` or the constructors in `Kit.Tensor.Construct.Create`. Check the dtype of any tensor you read from another source before you rely on its digits. Use `Dtypes.bytes` and `Dtypes.name` from `Kit.Core.Types.DType` to report what a dtype costs and holds.

The matrix products in [Kit.Tensor.Ops.Linalg](../api/tensor/) use the promotion rule shown here, so a narrow input meets a wide one and the result takes the wide dtype.

## Exercises

1. Predict whether `1 + 2^-8` can be told from one in float16, then in bfloat16. Use the bit counts in the mathematics section, and check your answer by changing the step in the program.
2. Predict the result of `40000 + 40000` in float16. Explain from the largest finite value why the answer is infinite.
3. Predict the dtype of the result of adding a float16 value and a float64 value. The output shows a mixed case with float32. Explain which rule you used.

## Where to go next

- [Tensors](tensors.md) introduces the dtype and device fields of a tensor.
- [Reductions and statistics](statistics.md) shows overflow in the softmax, a related problem.
- [Linear systems and least squares](linear-systems.md) solves systems whose answers carry the rounding described here.
- [Quantized weights](quantization.md) goes below sixteen bits.
- The [dtype part of the tensor unit](../api/tensor/) lists every dtype and its promotion rules.
