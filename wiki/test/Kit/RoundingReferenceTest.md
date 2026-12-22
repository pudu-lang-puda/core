---
type: test
path: "@root/test/Kit/RoundingReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, kit, precision, rounding, storage]
---

# RoundingReferenceTest

Qualification suite for narrow floating formats. Values rounded to Float32, Float16, and BFloat16 equal the reference bits, and values written to each dtype equal the reference bytes and read back exactly. The file holds one suite, `RoundingReference`, whose cases run in memory. A case passes when a `Rules` schema accepts the collected facts.

## Principle

Expected bits for Float32 and Float16 come from the platform's C conversion, which is the rounding the kernels use. Expected bits for BFloat16 come from exact rational arithmetic, which leaves no rounding in the reference. Written bytes are fixed in the test.

## Checks

| Group | Check |
| ----- | ----- |
| Rounding | Float32 values at ties, at the underflow boundary of both signs, at the subnormal quantum, and at the overflow boundary round to the reference bits |
| Rounding | Float16 values at ties, at the subnormal and overflow boundaries, and at both signs round to the reference bits |
| Rounding | BFloat16 values at ties, at the subnormal boundary, and at the overflow boundary round to the reference bits |
| Rounding | Infinities stay infinite, and NaN stays NaN for Float32, Float16, and BFloat16 |
| Written | Float32 values, including signed zero, the smallest subnormal, the negative maximum, and infinity, encode to the reference bytes and decode to the same bits |
| Written | Float16 and BFloat16 values, including signed zero and the smallest subnormal, encode to the reference bytes and decode to the same bits |
| Written | Int8, Int16, UInt32, and Int64 values encode to the reference bytes and decode to the same values |
| Written | An empty Float32 array encodes to no bytes |

## Scope

- The rounding rule is in [[src/Kit/Core/Numeric/Precision]].
- The bit layouts and byte packing are in [[src/Kit/Tensor/Storage/Codec]].
- The dtypes are in [[src/Kit/Core/Types/DType]].

## Grill Log

- **Q:** Why are Float32 and Float16 expected bits taken from the platform's C conversion?
  **A:** The kernels round through the same conversion, so it is an independent reference. _Rationale:_ the claim is that this package matches what the platform rounds to. _Rejected:_ expected bits from this package's own rounding, which would share its faults. **RESOLVED**
- **Q:** Why is BFloat16 checked with exact rational arithmetic?
  **A:** Exact rational arithmetic gives the correctly rounded value without any rounding in the reference, so it is an independent check at this format. _Rejected:_ a reference that rounds in binary64 first, which would round twice. **RESOLVED**
- **Q:** Why check ties, subnormal boundaries, and both sides of overflow?
  **A:** Those are the inputs where rounding rules differ. Ordinary values seldom land on a tie. _Rejected:_ random values alone, which rarely reach these inputs. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Core/Numeric/Precision]]
- [[src/Kit/Tensor/Storage/Codec]]
