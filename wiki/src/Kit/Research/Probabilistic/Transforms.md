---
type: module
unit: research
tier: Probabilistic
source: src/Kit/Research/Probabilistic/Transforms.pudu
---

# `Kit.Research.Probabilistic.Transforms`

Bijective probability-distribution transforms (`Identity`, `Exp`, `Sigmoid`, `Tanh`, `Softplus`) with forward, inverse, and log-abs-det-Jacobian evaluation plus `bijectTo` constraint mapping, all dispatched through `const` factory tables.

## Exports

- `TransformKind`, `ConstraintKind`
- `bijectTo`, `forwardTransform`, `inverseTransform`, `logAbsDetJacobian`

## Requires

- `Kit.Core.Numeric.Elementary`: `softplus`, `log`, `logit`, `atanh`, and `expm1`, for the forward, inverse, and log-Jacobian terms of the transforms.

## Grill Log

- **Q**: Why dispatch all four transform operations through `const` maps?
  **A**: Zero `match` ladders and instant $O(1)$ lookup for every closed transform and constraint enum variant.
- **Q**: Why does the inverse softplus use `expm1`?
  **A**: The inverse is `y + log(-expm1(-y))`. Forming `exp(-y)` and subtracting it from one loses the digits of `1 - exp(-y)` when `y` is small, and `expm1` keeps them. _Rationale:_ an accurate inverse for small `y`. _Rejected:_ `log(exp(y) - 1)`, which cancels when `y` is small. **RESOLVED**

## Referenced by

- [[src/Kit/Research/README]]
