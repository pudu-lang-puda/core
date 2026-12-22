---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Math.pudu
---

# `Kit.Tensor.Ops.Math`

Extended unary trigonometric, hyperbolic, rounding, binary math, logical, fused elementwise, and numerical-predicates kernels dispatched through `const` kind-keyed factory tables (`UNARY_TABLE`, `BINARY_TABLE`).

## Exports

- `UnaryMath` (`Tan`, `Asin`, `Acos`, `Atan`, `Sinh`, `Cosh`, `Asinh`, `Acosh`, `Atanh`, `Exp2`, `Expm1`, `Log2`, `Log10`, `Log1p`, `Cbrt`, `Ceil`, `Round`, `Trunc`, `Frac`, `Sign`, `Signbit`)
- `BinaryMath` (`Atan2`, `Copysign`, `Fmod`, `Remainder`, `Hypot`, `Heaviside`, `Fmax`, `Fmin`, `LogicalAnd`, `LogicalOr`, `LogicalXor`)
- `unaryMath`, `binaryMath`, `logicalNot`
- `lerp`, `addcmul`, `addcdiv`, `nanToNum`
- `isnan`, `isinf`, `isfinite`, `isclose`, `allclose`

## Requires

- `Kit.Core.Numeric.Elementary`: `asin`, `acos`, `asinh`, `acosh`, `atanh`, `expm1`, `log2`, `log10`, `log1p`, `roundEven` (for `Round`), `fmod`, `remainder`, `copySign` (for `Copysign`), and `isSignNegative` (for `Signbit`).
- `Std.Math.Float`: the remaining scalar functions, such as `tan`, `atan`, `sinh`, `cosh`, `cbrt`, `atan2`, and `hypot`.

## Behaviour

- `Round` sends a tie to the even neighbour, so rounding many values has no drift.
- `isclose` treats two equal infinities as close. An infinity is close only to itself.
- `Heaviside` returns NaN for a NaN first operand, and returns its second operand when the first is zero.

## Grill Log

- **Q**: Why dispatch `UnaryMath` and `BinaryMath` via `const` maps?
  **A**: Enforces the factory-table invariant for closed `Kind` enums with zero `if`/`match` ladders.
- **Q**: Why do the scalar formulas come from `Kit.Core.Numeric.Elementary` and `Kit.Core.Numeric.Gamma`?
  **A**: Each formula has one definition in core, with its limits, its digits near zeros, and its handling of large operands. This module lifts those scalars across tensors and keeps only the dispatch. _Rationale:_ the tensor kernels, the losses, and the distributions use one definition. _Rejected:_ local copies, which carried their own limits and lost digits near the zeros. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/PointwiseReferenceTest]]
