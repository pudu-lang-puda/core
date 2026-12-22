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

### Governance

- Norms read `Elementary.sqrt`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: How do random distribution draws advance PRNG state?
  **A**: Every draw takes `stream: &Stream` and threads the updated `Stream` value across elements, returning `Drawn[Tensor]` to match `Kit.Tensor.Construct.Create`.
- **Q**: How are complex tensors represented without a separate complex storage dtype?
  **A**: Real and imaginary components are carried in `ComplexPair` (`Kit.Tensor.Ops.Signal`), with `viewAsComplex` and `viewAsReal` converting between `ComplexPair` and trailing-dimension `[..., 2]` tensors.
- **Q**: How does `vmap` run its callback over the rows of a batch?
  **A**: `vmap` passes each row of the leading axis through `Kit.Tensor.Ops.Mapping.over`, which checks that every answer shares one shape and stacks the answers on axis zero. The callback type is unchanged. _Rationale:_ one mapping path for every per-row call. _Rejected:_ a row loop kept in this module.
- **Q**: Does `einsum` evaluate any equation?
  **A**: It takes two operands and evaluates the equation through `LinalgAdv.einsum2`, which evaluates it through [[src/Kit/Tensor/Ops/Einsum]]. Every two-operand equation that `Einsum` accepts is accepted here. _Rationale:_ one parser and one evaluation path. _Rejected:_ a second parser in this module. **RESOLVED**

- **Q**: Which module draws the Bernoulli, binomial, Poisson, and geometric samples?
  **A**: `Kit.Random.Sources.Sampling`. Each parameter in the tensor is drawn through one sampler, in row-major order, and the stream is threaded through every draw. A parameter outside the sampler's domain fails the whole call. **RESOLVED**
- **Q**: What does `cauchy` refuse?
  **A**: A median that is not finite, and a sigma that is not finite or not above zero. **RESOLVED**
- **Q**: What does `logNormal` refuse?
  **A**: A mean that is not finite, and a std that is not finite or not above zero. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[src/Kit/Tensor/Ops/Mapping]]
