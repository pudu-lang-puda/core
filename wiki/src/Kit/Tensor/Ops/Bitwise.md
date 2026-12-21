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

## Grill Log

- **Q**: Why guard shift counts in `leftShift`/`rightShift`?
  **A**: Prevents undefined shift behavior for negative or `>= 63` shift amounts.

## Referenced by

- [[src/Kit/Tensor/README]]
