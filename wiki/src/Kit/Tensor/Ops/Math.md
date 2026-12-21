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

## Grill Log

- **Q**: Why dispatch `UnaryMath` and `BinaryMath` via `const` maps?
  **A**: Enforces the factory-table invariant for closed `Kind` enums with zero `if`/`match` ladders.

## Referenced by

- [[src/Kit/Tensor/README]]
