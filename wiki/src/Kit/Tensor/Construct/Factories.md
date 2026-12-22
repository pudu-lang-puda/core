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

## Governance

- `logspace` and `geomspace` compute their exponents in float64 whatever the output dtype.
- For an integer dtype, a value within rounding error of an integer becomes that integer, because the cast to the integer dtype truncates toward zero and would otherwise turn a computed `99.9999...` into `99`.

## Grill Log

- **Q**: Why a separate `Factories` module instead of adding to `Create`?
  **A**: Keeps `Create` focused on core fills and ranges while keeping both modules well below 500 lines inside the `Construct` tier.
- **Q**: How does `geomspace` preserve sign for negative intervals?
  **A**: Refuses zero or opposite-sign endpoints, computes the geometric ramp in log-magnitude space, and restores the shared sign with exact endpoints.
- **Q:** Why compute the exponents in float64 when the output dtype is an integer?
  **A:** The exponent is the quantity that must be exact, and a narrow dtype would round it before the power is taken. The result is then rounded onto the integer grid once, so a value near 100 lands on 100. _Rationale:_ one rounding step at the end. _Rejected:_ computing in the output dtype, which rounds the exponent first. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(base > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(base > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
