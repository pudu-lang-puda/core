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

## Contract

- `sort` and `argsort` place values by [[src/Kit/Tensor/Ops/Order]] `ranked`: ascending puts NaN last, descending puts NaN first, and tied values keep their original order.
- `cummax` and `cummin` carry NaN forward: once a NaN is seen, every later position is NaN.
- `logsumexp` answers NaN when any value in the row is NaN, and the infinite maximum when the row maximum is infinite.

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Order]].

## Grill Log

- **Q**: Why does `searchsorted` use binary search instead of linear scan?
  **A**: Guarantees $O(\log N)$ per query value so large boundary tables scale cleanly.
- **Q**: How does `logsumexp` avoid overflow?
  **A**: Shifts each row by its maximum before exponentiating and adds the shift back after taking the natural logarithm.
- **Q**: Why does `cummax` carry NaN forward instead of skipping it?
  **A**: A running maximum that skips NaN reports a finite value after a failed element, which hides the failure from every later position. _Rejected:_ skipping NaN. **RESOLVED**
- **Q**: Why does `logsumexp` answer NaN for a NaN value instead of ignoring it?
  **A**: A sum that skips a NaN term looks like a valid total, so a NaN term makes the answer NaN and the failure stays visible. An infinite maximum makes the total infinite, and shifting by that maximum would compute infinity minus infinity, so that case is answered directly. _Rejected:_ ignoring NaN in the maximum. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/OrderingTest]]
