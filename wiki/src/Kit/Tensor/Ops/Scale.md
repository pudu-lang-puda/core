---
type: module
path: "@root/src/Kit/Tensor/Ops/Scale.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, scale, exact, binary]
aliases: [Scale, Binary Scale]
---

# Scale

> `@Kit.Tensor.Ops.Scale`: the power-of-two scale that brings a tensor's largest magnitude into `[1, 2)`.

## Purpose

Gives the decompositions one exact scale for their input. Multiplying or dividing a binary64 value by a power of two changes only its exponent, so scaling adds no rounding. After scaling, the largest magnitude lies in `[1, 2)`, which makes absolute tolerances and squared entries meaningful whatever the size of the input.

## Interface

### Signatures

```pudu
export fn binaryScale(tensor: &Tensor, name: Str) -> Result[Float64, KitError]
```

### Governance

- Returns a power of two `2^k` such that multiplying the tensor by it puts the largest magnitude into `[1, 2)`.
- A zero tensor returns 1.
- A tensor holding NaN or infinity is refused with `InvalidArgument`. The message names `name`, the operation that asked for the scale.
- A largest magnitude whose power of two would exceed the largest finite binary64 value is refused with `InvalidArgument`.

### Linkage

- **Requires:** `Std.Math.Float`, `Kit.Core.Errors.Error`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** [[src/Kit/Tensor/Ops/Decomp]] (`qr`), [[src/Kit/Tensor/Ops/Eigen]] (`eigh`, `svd`).

## Algorithm

1. Scan the values. Refuse with `InvalidArgument` when any value is NaN or infinite.
2. Take the largest magnitude `m`. When `m` is zero, return 1.
3. Read the exponent `e` of `m` from its binary64 representation, so the value is exact at powers of two and no logarithm is involved.
4. Return `2^(-e)`.

## Negative Logic (Prohibited Paths)

- Do not scale by a computed factor such as `1 / m`. Only powers of two are exact.
- Do not scale NaN or infinity. The refusal comes before any arithmetic.
- Do not undo a scale by dividing with a factor that is not a power of two.

## Edge Cases

- An all-zero tensor returns 1, and its scaled form is zero.
- A single entry equal to a power of two scales to exactly 1.
- Scale depends on magnitude only, so a negative entry gives the same scale as its absolute value.

## Depth

DEPTH MODERATE. One exact function replaces a per-caller norm and rescale. Deletion test: each decomposition would repeat the scan and risk an inexact factor.

## Grill Log

- **Q:** Why scale by a power of two and not by any convenient factor?
  **A:** Multiplying or dividing a binary64 value by a power of two changes only its exponent. Scaling and unscaling therefore add no rounding, and the scaled entries carry the same significands as the input. _Rationale:_ the decompositions keep the relative accuracy of the original matrix. _Rejected:_ scaling by `1 / m`, which rounds every entry. **RESOLVED**
- **Q:** Why scale at all, when the decompositions could use relative tolerances?
  **A:** Absolute tolerances treat a tiny matrix as zero, so a matrix with entries near `1e-20` would look like the zero matrix. Squares of the entries overflow for a huge matrix. Scaling brings every input into the range where the tolerances and the squares are meaningful. _Rejected:_ relative tolerances alone, which still overflow in the squares. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/Ops/Decomp]] · [[src/Kit/Tensor/Ops/Eigen]] · [[test/Kit/FactorTest]]
