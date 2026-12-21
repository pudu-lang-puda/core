---
type: module
unit: research
tier: Probabilistic
source: src/Kit/Research/Probabilistic/TransformApi.pudu
---

# `Kit.Research.Probabilistic.TransformApi`

High-level constraint and transform helpers for probabilistic modeling: `DependentConstraint` with `dependent`, `transformTo` delegating to `Kit.Research.Probabilistic.Transforms.bijectTo`, and `broadcastAll` delegating to `Kit.Tensor.Compose.ShapeOps.broadcastTensors`.

## Exports

- `DependentConstraint`
- `dependent`, `transformTo`, `broadcastAll`

## Grill Log

- **Q**: Why does `dependent` return `Result[DependentConstraint, KitError]` instead of clamping negative `eventDim` to zero?
  **A**: Validators refuse invalid inputs rather than silently supplying defaults; negative event dimensions are rejected with `InvalidArgument`.
- **Q**: Why do `transformTo` and `broadcastAll` delegate to `Transforms.bijectTo` and `ShapeOps.broadcastTensors`?
  **A**: Keeping a single source of truth for constraint bijections and shape broadcasting prevents behavioral drift across tiers.

## Referenced by

- [[src/Kit/Research/README]]
