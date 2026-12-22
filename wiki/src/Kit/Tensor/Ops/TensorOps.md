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

### Governance

- The standard deviation reads `Elementary.sqrt`, so an undefined variance gives an undefined standard deviation.

## Grill Log

- **Q**: Why return `(Float64, Float64)` from `aminmax`/`varMean`/`stdMean`?
  **A**: Computes both statistics in a single pass without intermediate tensor allocations.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(q >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(q >= 0.0)`, `!(q <= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
