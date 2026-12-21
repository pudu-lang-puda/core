---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/BatchNormOps.pudu
---

# `Kit.Nn.Layers.BatchNormOps`

Low-level stateless batch-normalization primitives for computing per-channel statistics, gathering distributed worker statistics (uniform and weighted counts), updating running moments, applying elementwise affine normalization, and computing backward reduction and input-gradient steps.

## Exports

- `BatchNormStats`
- `batchNormStats`
- `batchNormGatherStats`
- `batchNormGatherStatsWithCounts`
- `batchNormUpdateStats`
- `batchNormElemt`
- `batchNormBackwardReduce`
- `batchNormBackwardElemt`

## Grill Log

- **Q**: How does `batchNormGatherStatsWithCounts` merge per-worker variances without losing numerical stability?
  **A**: It recovers each worker's biased variance from `invstd`, computes the count-weighted global mean, and combines within-worker variance and squared mean deviations `(mean_w - globalMean)^2` weighted by `counts[w]` before inverting `sqrt(globalVar + eps)`. **RESOLVED**
- **Q**: What tensor layouts do the batch-normalization ops accept?
  **A**: Any rank `>= 2` tensor `[N, C, *spatial]`, treating trailing dimensions as a flattened spatial extent of size `1` for rank-2 inputs. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
