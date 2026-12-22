---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/PadOps.pudu
---

# `Kit.Nn.Layers.PadOps`

1D and 2D constant, zero, reflection, replication, and circular padding layers plus channel-wise `softmax2d` and `instanceNorm1d` / `instanceNorm3d`.

## Exports

- `PadMode` (`ConstantMode`, `ReflectMode`, `ReplicateMode`, `CircularMode`)
- `constantPad1d`, `zeroPad1d`, `reflectionPad1d`, `replicationPad1d`, `circularPad1d`
- `constantPad2d`, `zeroPad2d`, `reflectionPad2d`, `replicationPad2d`, `circularPad2d`
- `softmax2d`, `instanceNorm1d`, `instanceNorm3d`

### Governance

- Instance normalization reads `Elementary.sqrt` for its standard deviation, so an undefined element gives an undefined statistic.

## Grill Log

- **Q**: Why centralize boundary index mapping in `mapIdx`?
  **A**: Keeps reflection, replication, and circular wrap-around consistent across 1D and 2D padding layers.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(eps > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(eps > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
