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
| `Layout` | `View` | Zero-copy `reshape`, `permute`, `transpose`, `slice`, `expand`, `squeeze` |
| `Construct` | `Create` | `zeros`, `ones`, `full`, `arange`, `linspace`, random initializers |
| `Ops` | `Elementwise`, `Reduce`, `Linalg` | Broadcast unary/binary ops, axis reductions, matmul and batched matmul |
| `Ops` | `Decomp`, `Eigen`, `Signal`, `Stats`, `Indexing` | Cholesky, LU, QR, `solve`, `inv`, Jacobi `eigh`, thin `svd`, FFT/STFT/log-mel, quantiles, `topk`/`cumsum`/`cumprod`/`clamp`/`triu`/`tril`/`scatterAdd` |
| `Compose` | `Join` | `concat`, `stack`, `split`, `pad`, `indexSelect`, `indexAdd` |
| `Sparse` | `Csr` | Compressed Sparse Row conversion, `spmv`, `spmm` |
