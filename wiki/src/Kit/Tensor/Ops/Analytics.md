---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Analytics.pudu
---

# `Kit.Tensor.Ops.Analytics`

Analytical reductions, cumulative extrema, sorting, order statistics, histograms, binary-search bucketization, set membership, and non-zero queries.

## Exports

- `prodAll`, `anyAll`, `allAll`, `nansum`, `nanmean`, `logsumexp`
- `cummax`, `cummin`, `diff`
- `sort`, `argsort`, `kthvalue`, `unique`

## Grill Log

- **Q**: Why does `searchsorted` use binary search instead of linear scan?
  **A**: Guarantees $O(\log N)$ per query value so large boundary tables scale cleanly.
- **Q**: How does `logsumexp` avoid overflow?
  **A**: Shifts each row by its maximum before exponentiating and adds the shift back after taking the natural logarithm.

## Referenced by

- [[src/Kit/Tensor/README]]
