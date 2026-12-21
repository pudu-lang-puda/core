---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/FinalCompat.pudu
---

# `Kit.Tensor.Ops.FinalCompat`

Portable tensor fill, diagonal fill, indexed reduction, axis-excluding norm, inclusive range, combinations, seeded distribution draws over `Kit.Random.Sources.Stream`, complex view conversions and accessors over `ComplexPair`, higher-order `einsum` / `vmap`, and `sliceInverse`.

## Exports

- `fill`, `fillDiagonal`, `indexReduce`, `normExceptDim`, `range`, `combinations`
- `bernoulli`, `binomial`, `poisson`, `geometric`, `cauchy`, `logNormal`
- `viewAsComplex`, `viewAsReal`, `adjoint`, `conj`, `real`, `imag`, `angle`
- `einsum`, `vmap`, `sliceInverse`

## Grill Log

- **Q**: How do random distribution draws advance PRNG state?
  **A**: Every draw takes `stream: &Stream` and threads the updated `Stream` value across elements, returning `Result[(Stream, Tensor), KitError]` to match `Kit.Tensor.Construct.Create`.
- **Q**: How are complex tensors represented without a separate complex storage dtype?
  **A**: Real and imaginary components are carried in `ComplexPair` (`Kit.Tensor.Ops.Signal`), with `viewAsComplex` and `viewAsReal` converting between `ComplexPair` and trailing-dimension `[..., 2]` tensors.
- **Q**: How does `vmap` stay free of inline function types?
  **A**: Its callback parameter uses `TryProjection[Tensor, Tensor, KitError]` from `Kit.Core.Functions.Callback`.

## Referenced by

- [[src/Kit/Tensor/README]]
