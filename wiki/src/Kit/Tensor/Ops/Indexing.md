---
type: module
unit: tensor
tier: Ops
module: Kit.Tensor.Ops.Indexing
tags: [module, tensor, ops, indexing, topk, cumsum]
---

# Kit.Tensor.Ops.Indexing

Indexing, selection, clamping, triangular masking, cumulative scans, and scatter-add operations on tensors.

## Contract

- `topk(tensor, k, axis, largest)`: returns `(values, indices)` of the first `k` positions of [[src/Kit/Tensor/Ops/Order]] `ranked`, descending when `largest` is true and ascending otherwise. NaN counts as the largest value in both directions, so it leads when `largest` is true and ends the ascending list when it is false.
- `cumsum(tensor, axis)` / `cumprod(tensor, axis)`: inclusive prefix sum and product along `axis`.
- `clamp(tensor, minVal, maxVal)`: elementwise clamping into `[minVal, maxVal]`.
- `triu(matrix, diagonal)` / `tril(matrix, diagonal)`: upper and lower triangular matrix masks.
- `scatterAdd(target, indices, src)`: accumulates `src` rows into `target` at 0-based row `indices`.

## Grill Log

- **Q:** Where do `topk`, `cumsum`, `clamp`, `triu`/`tril`, and `scatterAdd` belong in `Kit.Tensor`?
  **A:** Resolved — Tier `Ops` in `Kit.Tensor.Ops.Indexing`, alongside `Elementwise`, `Reduce`, `Linalg`, and `Stats`, with zero new unit dependencies.
- **Q:** Why should `topk` take its values from the shared order rather than its own comparison?
  **A:** A separate comparison placed NaN differently from `sort`, so the largest values and the sorted array disagreed about the same NaN. Taking the first `k` of one ranking keeps them consistent. _Rejected:_ a local NaN rule inside `topk`. **RESOLVED**

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Tensor/Storage/Tensor]]
- [[test/Kit/OrderingTest]]
