---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/TensorOps.pudu
---

# `Kit.Tensor.Ops.TensorOps`

Joint extrema and moment queries, NaN-safe quantiles, consecutive deduplication, interleaved repetition, row index copy, ragged segment reductions, multi-index unravelling, `argwhere`, and `diagonalScatter`.

## Exports

- `ReduceMode` (`SumMode`, `ProdMode`, `MeanMode`, `MaxMode`, `MinMode`)
- `aminmax`, `varMean`, `stdMean`, `nanquantile`, `nanmedian`
- `uniqueConsecutive`, `repeatInterleave`, `indexCopy`, `segmentReduce`
- `unravelIndex`, `argwhere`, `diagonalScatter`

## Grill Log

- **Q**: Why return `(Float64, Float64)` from `aminmax`/`varMean`/`stdMean`?
  **A**: Computes both statistics in a single pass without intermediate tensor allocations.

## Referenced by

- [[src/Kit/Tensor/README]]
