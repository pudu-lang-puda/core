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
| `Ops` | `Elementwise`, `Direct`, `Access`, `Methods`, `CastsAndMeta`, `Math`, `Special`, `SpecialExt`, `Bitwise`, `Reduce`, `Linalg` | Broadcast ops, dtype casts (`half`/`float32`/`double`/`long`), `sumToSize`, `maskedScatter`, `cov`/`corrcoef`, `dist` |
| `Ops` | `Decomp`, `Eigen`, `LinalgExt`, `LinalgAdv`, `LinalgComplete`, `LinalgEx`, `MatrixOps`, `NumericExt`, `FinalExt`, `FinalCompat`, `Signal`, `Spectral`, `SpectralExt`, `Spectral3d`, `FftN`, `Stats`, `Indexing`, `Analytics`, `TensorOps` | Cholesky/LU/QR/LDL/SVD/polar/`geqrf`/`eigvals`/`matrixExp`/`einsum`/`vmap`/`sliceInverse`, 1D/2D/3D/N-D FFT, Sobol, `histogram`/`topk`/`sort`/`scatterReduce` |
| `Compose` | `Join`, `Combine`, `ShapeOps` | `concat`, `vstack`, `hstack`, `dstack`, `columnStack`, `hsplit`/`vsplit`, `gather`/`scatter`, `kron`, `cross`, `cdist`, `tensordot`, `randperm`/`multinomial` |
| `Sparse` | `Csr`, `SparseOps`, `Formats`, `BlockFormats` | CSR, COO, CSC, BSR, BSC, and semi-structured 2:4 sparse matrices, `coalesce`, `spdiags`, `sparseMask`, SDDMM (`sampledAddmm`), `spmv`, `spmm`, `spsolve` |
