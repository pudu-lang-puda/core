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
| `Ops` | `Elementwise`, `Direct`, `Access`, `Methods`, `Math`, `Special`, `SpecialExt`, `Bitwise`, `Reduce`, `Linalg` | Broadcast unary/binary/trig/hyperbolic/special/logical/bitwise ops, `sumToSize`, `maskedScatter`, `invertPermutation`, `cov`/`corrcoef`, `dist` |
| `Ops` | `Decomp`, `Eigen`, `LinalgExt`, `LinalgAdv`, `LinalgComplete`, `MatrixOps`, `NumericExt`, `FinalExt`, `Signal`, `Spectral`, `SpectralExt`, `Spectral3d`, `Stats`, `Indexing`, `Analytics`, `TensorOps` | Cholesky/LU/QR/LDL/SVD/polar/`eigvals`/`matrixExp`/`einsum2`/`lobpcgTop1`, 1D/2D/3D/Hermitian FFT, Sobol, `histogram`/`topk`/`sort`/`scatterReduce`/`argwhere` |
| `Compose` | `Join`, `Combine`, `ShapeOps` | `concat`, `vstack`, `hstack`, `dstack`, `columnStack`, `hsplit`/`vsplit`, `gather`/`scatter`, `kron`, `cross`, `cdist`, `tensordot`, `randperm`/`multinomial` |
| `Sparse` | `Csr`, `SparseOps` | CSR & COO sparse matrices, `coalesce`, `spdiags`, `sparseMask`, SDDMM (`sampledAddmm`), `spmv`, `spmm`, `spsolve` |
