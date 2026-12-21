---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Special.pudu
---

# `Kit.Tensor.Ops.Special`

Special mathematical functions dispatched through `const` kind-keyed factory tables (`SPECIAL_UNARY`, `SPECIAL_BINARY`).

## Exports

- `SpecialUnary` (`Erf`, `Erfc`, `Erfinv`, `Lgamma`, `Digamma`, `I0`, `Sinc`, `Logit`, `Expit`, `Ndtr`)
- `SpecialBinary` (`Logaddexp`, `Logaddexp2`, `Xlogy`)
- `specialUnary`, `specialBinary`

## Grill Log

- **Q**: Why separate `Special` from `Math`?
  **A**: Keeps both modules cohesive and well under 500 lines while grouping transcendental special functions cleanly.

## Referenced by

- [[src/Kit/Tensor/README]]
