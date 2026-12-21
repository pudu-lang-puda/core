---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Direct.pudu
---

# `Kit.Tensor.Ops.Direct`

Ergonomic one-call wrappers over `Elementwise`, `Bitwise`, `Math`, `Reduce`, and `Tensor` (`abs`, `neg`, `sqrt`, `rsqrt`, `sin`, `cos`, `exp`, `log`, `tanh`, `pow`, `eq`, `ne`, `lt`, `le`, `gt`, `ge`, `whereSelect`, `bitwiseAnd`/`Or`/`Xor`/`LeftShift`/`RightShift`, `amin`/`amax`, `arccos`/`arcsin`/`arctan`/`arctan2`, `clone`, `numel`, `dim`).

## Grill Log

- **Q**: Why provide `Direct` wrappers when `Elementwise.unary`/`binary` already exist?
  **A**: Gives concise call-site ergonomics (`Direct.abs(&x)`, `Direct.where(&m, &a, &b)`) while delegating 100% of execution to the single-source `const` factory tables.

## Referenced by

- [[src/Kit/Tensor/README]]
