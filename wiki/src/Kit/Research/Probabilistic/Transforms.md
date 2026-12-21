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

## Grill Log

- **Q**: Why dispatch all four transform operations through `const` maps?
  **A**: Zero `match` ladders and instant $O(1)$ lookup for every closed transform and constraint enum variant.

## Referenced by

- [[src/Kit/Research/README]]
