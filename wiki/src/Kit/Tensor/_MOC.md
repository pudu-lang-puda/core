---
type: moc
path: "@root/src/Kit/Tensor"
tags: [moc, tensor]
---

# Tensor unit

The tensor unit is layered in five tiers, lowest first: Storage, Layout, Construct, Ops, Compose. A module imports only from its own tier or a lower one. Storage holds the value; every other tier re-reads, fills, computes on, or joins it without changing the lanes.

## Storage

- [[Tensor]]: the strided tensor record over shared packed lanes; rounding on write, layout queries (contiguous, dense, positions), element access, and casts.

## Layout

- [[View]]: reshape, permute, transpose, slice, select, unsqueeze, squeeze, expand; metadata-only except a reshape of a non-contiguous source.

## Construct

- [[Create]]: constant, range, identity, and seeded random tensors; random construction threads the stream explicitly.

## Ops

- [[Elementwise]]: broadcasting binary, unary, comparison, choose, and masked fill; const-table dispatch with scalar oracle definitions and native lane kernels.
- [[Reduce]]: sum, mean, extremes, product along an axis or over all elements; binary64 accumulation, NaN propagation, first-occurrence argument search.
- [[Linalg]]: batched matrix product with broadcast batch axes and a rule choosing dot or row kernels; softmax and log-softmax with maximum shifting.

## Compose

- [[Join]]: concatenation, stacking, splitting, padding, and index selection; validation before assembly, dense results.
