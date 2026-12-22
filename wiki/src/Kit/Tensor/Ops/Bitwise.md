---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Bitwise.pudu
---

# `Kit.Tensor.Ops.Bitwise`

Bitwise integer operations dispatched via a `const` factory table (`BITWISE_TABLE`), plus `bitwiseNot`, `ldexp`, `frexp`, `rsub`, `trueDivide`, `floatPower`, and row `renorm`.

## Exports

- `BitwiseOp` (`BitAnd`, `BitOr`, `BitXor`, `LeftShift`, `RightShift`), `FrexpResult`
- `bitwise`, `bitwiseNot`, `ldexp`, `frexp`, `rsub`, `trueDivide`, `floatPower`, `renorm`

### Governance

- Scaling by a power of two reads `Elementary.power`, and norms read `Elementary.sqrt` and `Elementary.power`, so an undefined element gives an undefined result.

## Grill Log

- **Q**: Why guard shift counts in `leftShift`/`rightShift`?
  **A**: Prevents undefined shift behavior for negative or `>= 63` shift amounts.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p >= 1.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p >= 1.0)`, `!(maxNorm > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
