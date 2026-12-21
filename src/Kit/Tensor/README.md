# `Kit.Tensor`

**Layer 1 — Numerical Primitives** · `Requires: core, random`

> Strided $N$-dimensional tensors, dense and sparse linear algebra, spectral analysis, and descriptive statistics over packed `binary64` SIMD lanes.

## Formulation

A tensor $T = (\mathcal{B}, \mathbf{s}, \boldsymbol{\sigma}, o)$ maps multi-index $\mathbf{i} = (i_0, \dots, i_{r-1})$ to storage offset:

$$
\text{idx}(\mathbf{i}) = o + \sum_{k=0}^{r-1} i_k \sigma_k
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Storage` | `Tensor`, `Physical` | Packed lane storage, rank/shape metadata, compact native-width physical buffers |
| `Layout` | `View`, `Transform` | Zero-copy `reshape`, `permute`, `transpose`, `slice`, `expand`, `squeeze`, `flattenRange`, `unflatten`, `moveaxis`, `flip`, `rot90`, `roll`, `repeat`, `chunk`, `unbind` |
| `Construct` | `Create`, `Factories` | `zeros`, `ones`, `full`, `arange`, `linspace`, `logspace`, `geomspace`, `diag`, `vander`, `meshgrid`, `blockDiag`, `cartesianProd`, random initializers |
| `Ops` | `Elementwise`, `Math`, `Special`, `Reduce`, `Linalg` | Broadcast unary/binary/trig/hyperbolic/special/logical ops, axis reductions, matmul and batched matmul |
| `Ops` | `Decomp`, `Eigen`, `LinalgExt`, `Signal`, `Spectral`, `Stats`, `Indexing`, `Analytics` | Cholesky/LU/QR/SVD/`pinv`/`lstsq`/`cond`/`slogdet`, FFT/2D-FFT/STFT/windows, `topk`/`sort`/`diff`/`logsumexp`/`searchsorted`/`histc` |
| `Compose` | `Join`, `Combine` | `concat`, `stack`, `vstack`, `hstack`, `dstack`, `split`, `pad`, `gather`, `scatter`, `maskedSelect`, `kron`, `cross`, `cdist`, `pdist`, `tensordot` |
| `Sparse` | `Csr` | Compressed Sparse Row conversion, `spmv`, `spmm` |
