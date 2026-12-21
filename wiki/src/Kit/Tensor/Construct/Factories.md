---
type: module
unit: tensor
tier: Construct
source: src/Kit/Tensor/Construct/Factories.pudu
---

# `Kit.Tensor.Construct.Factories`

Structured tensor constructors extending `Kit.Tensor.Construct.Create` with template-matched factories, linear/logarithmic/geometric grids, diagonal extraction and embedding, Vandermonde matrices, 2D coordinate meshgrids, triangular index pairs, block-diagonal assembly, Cartesian products, and minimum-rank promotion.

## Exports

- `zerosLike`, `onesLike`, `randLike`, `randnLike`
- `linspace`, `logspace`, `geomspace`
- `eyeRect`, `diag`, `vander`, `meshgrid`
- `trilIndices`, `triuIndices`, `blockDiag`, `cartesianProd`
- `atleast1d`, `atleast2d`, `atleast3d`

## Grill Log

- **Q**: Why a separate `Factories` module instead of adding to `Create`?
  **A**: Keeps `Create` focused on core fills and ranges while keeping both modules well below 500 lines inside the `Construct` tier.
- **Q**: How does `geomspace` preserve sign for negative intervals?
  **A**: Refuses zero or opposite-sign endpoints, computes the geometric ramp in log-magnitude space, and restores the shared sign with exact endpoints.

## Referenced by

- [[src/Kit/Tensor/README]]
