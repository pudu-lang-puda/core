---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/FunctionalFinal.pudu
---

# `Kit.Nn.Layers.FunctionalFinal`

Stateless scaled dot-product attention, fused linear cross-entropy, 3D fractional max pooling, feature-wise dropout and alpha-dropout, 2D upsampling facade, scaled/grouped matrix multiplication, global unstructured L1 pruning, and stateless gradient clipping utilities.

## Exports

- `scaledDotProductAttention`
- `linearCrossEntropy`
- `fractionalMaxPool3d`
- `featureAlphaDropout`, `featureDropout`
- `upsample`
- `scaledMm`, `scaledAddmm`, `groupedMm`
- `globalUnstructured`
- `clipGradValue`, `clipGradsWithNorm`

## Grill Log

- **Q**: Why implement `scaledDotProductAttention` directly in `Layers` instead of importing `Kit.Nn.Attention`?
  **A**: `units.toml` places `Layers` below `Attention` in the `nn` tier order, so importing `Attention` would violate the dependency DAG. **RESOLVED**
- **Q**: How does `linearCrossEntropy` fuse the projection and loss without materializing an `[n, c]` logits matrix?
  **A**: It computes row dot products against `weight` in a single pass per sample using online log-sum-exp accumulation (`O(1)` extra memory per row), then subtracts the target class logit. **RESOLVED**
- **Q**: How does `globalUnstructured` handle tie magnitudes at the pruning threshold?
  **A**: It prunes all elements strictly below the `k`-th sorted magnitude first, then consumes the remaining tie quota in deterministic tensor-and-element order so the total pruned count equals `floor(amount * total)` exactly. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
