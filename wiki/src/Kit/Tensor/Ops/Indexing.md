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

- `topk(tensor, k, axis, largest)`: returns `(values, indices)` of the top-`k` elements along `axis`.
- `cumsum(tensor, axis)` / `cumprod(tensor, axis)`: inclusive prefix sum and product along `axis`.
- `clamp(tensor, minVal, maxVal)`: elementwise clamping into `[minVal, maxVal]`.
- `triu(matrix, diagonal)` / `tril(matrix, diagonal)`: upper and lower triangular matrix masks.
- `scatterAdd(target, indices, src)`: accumulates `src` rows into `target` at 0-based row `indices`.

## Grill Log

- **Q:** Where do `topk`, `cumsum`, `clamp`, `triu`/`tril`, and `scatterAdd` belong in `Kit.Tensor`?
  **A:** Resolved — Tier `Ops` in `Kit.Tensor.Ops.Indexing`, alongside `Elementwise`, `Reduce`, `Linalg`, and `Stats`, with zero new unit dependencies.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Tensor/Storage/Tensor]]
