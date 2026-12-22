---
type: moc
path: "@root/src/Kit/Tensor"
tags: [moc, tensor]
---

# Tensor unit

The tensor unit is layered in six tiers, lowest first: Storage, Layout, Construct, Ops, Compose, Sparse. A module imports only from its own tier or a lower one. Storage holds the value; every other tier re-reads, fills, computes on, or joins it without changing the lanes.

## Storage

- [[Tensor]]: the strided tensor record over shared packed lanes; rounding on write, layout queries (contiguous, dense, positions), element access, and casts.
- [[Codec]]: the single table of exact little-endian bit layouts for every storage dtype; `encode` and `decode` on lanes, refusing complex dtypes and 64-bit integers beyond 2^53 on decode.

## Layout

- [[View]]: reshape, permute, transpose, slice, select, unsqueeze, squeeze, expand; metadata-only except a reshape of a non-contiguous source.

## Construct

- [[Create]]: constant, range, identity, and seeded random tensors; random construction threads the stream explicitly.

## Ops

- [[Elementwise]]: broadcasting binary, unary, comparison, choose, and masked fill; const-table dispatch with scalar oracle definitions and native lane kernels.
- [[Reduce]]: sum, mean, extremes, product along an axis or over all elements; binary64 accumulation, NaN propagation, first-occurrence argument search.
- [[Linalg]]: batched matrix product with broadcast batch axes and a rule choosing dot or row kernels; softmax and log-softmax with maximum shifting.
- [[Decomp]]: linear algebra decompositions (Cholesky, LU, QR), matrix norms, trace, outer product, determinant, linear solver, and matrix inverse.
- [[Einsum]]: sums of products named by axis letters for any number of operands, evaluated as a chain of batched matrix products.
- [[Stats]]: descriptive statistics (mean, variance, std, median, quantile, covariance, correlation) and axis-wise argmax/argmin.
- [[Order]]: the one total order for floating values, NaN after every number; stable ranking shared by sort, topk, and quantile.
- [[Scale]]: the power-of-two scale that brings a tensor's largest magnitude into [1, 2), refusing NaN and infinity.
- [[Signal]]: spectral windows (Hann, Hamming), radix-2 FFT / exact DFT, IFFT, power spectrum, STFT, mel filterbanks, and log-mel spectrograms.
- [[Mapping]]: a function of several tensors applied once per position of a chosen axis of each, with the answers stacked on one axis.

## Compose

- [[Join]]: concatenation, stacking, splitting, padding, and index selection; validation before assembly, dense results.

## Sparse

- [[Csr]]: Compressed Sparse Row 2D matrix representation, dense conversions, density queries, SpMV, and SpMM.
