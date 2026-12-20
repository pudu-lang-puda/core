---
type: module
path: "@root/src/Kit/Core/Numeric/Precision.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, precision]
aliases: [Precision, dtype-rounding]
---

# Precision

> `@Kit.Core.Numeric.Precision`: rounding a binary64 value onto the value set of a narrower dtype.

## Purpose

Tensors store every element as binary64 and round onto their dtype on each write. A float32 tensor therefore holds exactly the values a binary32 kernel could produce for that write. This module supplies the rounding rule for each dtype: round to nearest with ties to even for floating formats, truncation with saturation for integers, and a truth mapping for bool.

## Interface

### Signatures

```pudu
export type Format = { mode: Mode, mantissa: Int, emin: Int, low: Float64, high: Float64 }

export type Mode = Exact | Floating | Whole | Truth

export fn format(dtype: DType) -> Format
export fn round(dtype: DType, value: Float64) -> Float64
export fn roundWith(fmt: &Format, value: Float64) -> Float64
export fn infinity() -> Float64
export fn pow2(exponent: Int) -> Float64
export fn halfEven(value: Float64) -> Float64
```

### Governance

- The format table holds one entry per dtype. Complex dtypes use the format of their real counterpart; callers round each part.
- `roundWith` takes a resolved format and is the form used inside element loops, so the table is read once per array rather than once per element.
- Binary64 and binary32 format parameters are fixed by the standard values of those formats. Altering them changes stored results across the package.

### Linkage

- **Requires:** [[DType]] (`@root/wiki/src/Kit/Core/Types/DType.md`).
- **Consumed by:** none inside the audited set.

## Algorithm

1. `round(dtype, value)` resolves the format with `format` and calls `roundWith`.
2. `roundWith` dispatches on the mode:
   - `Exact` returns the value unchanged.
   - `Truth` returns one for any non-zero value and zero otherwise.
   - `Whole` calls `roundWhole`.
   - `Floating` calls `roundFloating`.
3. `roundFloating`:
   1. Zero, NaN, and infinities return unchanged.
   2. Read the binary64 exponent of the value by extracting bits 52 to 62 and removing the bias.
   3. The working exponent is the larger of that exponent and the format's minimum normal exponent. The minimum keeps subnormal results on a fixed quantum.
   4. The quantum is two to the power of the working exponent minus the stored mantissa bits.
   5. Divide by the quantum, round with `halfEven`, multiply back.
   6. A result above the format's maximum finite value becomes infinity. A result below its negative maximum becomes negative infinity.
4. `roundWhole`:
   1. NaN becomes zero.
   2. Truncate toward zero.
   3. Saturate to the format's low and high bounds.
5. `halfEven(value)`: split into the floor and the fraction. A fraction above one half rounds up, below one half rounds down, and exactly one half rounds to whichever neighbor is even.
6. `pow2(exponent)` builds the binary64 value directly from the biased exponent field. Exponents outside the normal range are split into two halves so each factor stays representable.

## Negative Logic (Prohibited Paths)

- Do NOT round with a conditional ladder on the dtype. Use the format table.
- Do NOT use round-half-away-from-zero. It disagrees with binary32 kernels on every tie.
- Do NOT saturate floating overflow. Overflow goes to infinity, as the kernels do.
- Do NOT let integer formats return NaN or infinity. Whole mode maps NaN to zero and saturates the rest.
- Do NOT round an integer dtype through the floating path. Their modes differ.

## Edge Cases

- Float64 and Complex128 use `Exact`, so the function is the identity, including for NaN.
- Floating overflow: a value that rounds to exactly the format's maximum plus half a quantum rounds to infinity; values below that round to the maximum finite value.
- Subnormal floating results are placed on the fixed quantum of the minimum normal exponent, so a tiny value can round to zero.
- Whole mode on Int64 and UInt64 saturates at 9223372036854774784.0 and 18446744073709549568.0, the largest binary64 lane values not above 2 to the power 63 minus one and 2 to the power 64 minus one. Saturation never leaves the range, so the saturated value is always an integer the dtype holds. Tested by the int64 and uint64 facts in CoreTest.
- Whole mode on NaN returns zero rather than NaN, so integer tensors never hold NaN.
- Truth mode treats NaN as non-zero and returns one.

## Depth

DEPTH DEEP. One public rounding entry, one hot form, and the format table that encodes every dtype's value set. Deletion test: removing the module forces each kernel to restate its own rounding, and each would drift on ties.

## Grill Log

- **Q:** Why round by bit manipulation rather than a narrower conversion?
  **A:** The language has no narrower float conversion. Exponent extraction reads the bit field, and the rounding is a scale by a power of two followed by an integer rounding, which is exact in binary64. _Rationale:_ the result is exactly the value set of the target format. _Rejected:_ approximate rounding by repeated addition, which mis-rounds near binades. **RESOLVED**
- **Q:** Which tie rule applies?
  **A:** Ties to even, through `halfEven`. _Rationale:_ it matches the default rule of the narrow formats that kernels use. _Rejected:_ ties away from zero, which differs on every exact tie. **RESOLVED**
- **Q:** Why do floats overflow to infinity while integers saturate?
  **A:** Floating formats have an infinity value; integer ranges do not. _Rationale:_ overflow must remain visible in floats and bounded in integers. _Rejected:_ saturating floats, which would hide overflow from the caller. **RESOLVED**
- **Q:** What are the saturation bounds of Int64 and UInt64?
  **A:** 9223372036854774784.0 and 18446744073709549568.0, the largest binary64 lane values not above each maximum. _Rationale:_ binary64 cannot hold 2 to the power 63 minus one or 2 to the power 64 minus one; the literal maxima round up to 2 to the power 63 and 2 to the power 64, one above the range. The chosen bounds keep every saturated value inside the range. Tested by the int64 and uint64 facts in CoreTest. _Rejected:_ the literal maxima (saturation yields a value one above the true maximum), and clamping after conversion (a second pass the saturating round already makes unnecessary). **RESOLVED**

## Variants

- Rejected: storing each dtype's rounding as a closure. Closures cost an indirect call per element and cannot be inspected by the table-completeness check.

## Referenced by

None inside the audited set.
