---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/FinalExt.pudu
---

# `Kit.Tensor.Ops.FinalExt`

Remaining portable tensor, linear-algebra, and spectral utilities: `histogram` with bin edges, `luUnpack`, `householderProduct`, `lobpcgTop1`, `tensorinv`, `tensorsolve`, `hfft2`, `ihfft2`, `complexConj`, `complexAngle`, and `fft2Magnitude`.

## Exports

- `HistogramResult`, `LuUnpacked`, `EigenPair`
- `histogram`, `luUnpack`, `householderProduct`, `lobpcgTop1`
- `tensorinv`, `tensorsolve`, `hfft2`, `ihfft2`, `complexConj`, `complexAngle`, `fft2Magnitude`

## Governance

- `lobpcgTop1` is a power iteration. It returns the eigenvalue of largest magnitude and its eigenvector, and it does not run the block LOBPCG method its name suggests.
- `lobpcgTop1` stops when the residual `|A v - value v|` is at most `tol` times `|value|`. It fails with `ResourceExhausted` when `maxIter` ends first, and never reports a value as converged after the budget is spent.
- The earlier stopping test compared successive values. It stopped at once when the first estimate was zero, because the comparison was relative to that zero. The residual test replaces it.
- Two eigenvalues of equal size and opposite sign leave the iteration without a limit, so the call is refused at `maxIter` with `ResourceExhausted`.

### Governance

- The total norm reads `Elementary.sqrt`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: Why does `tensorinv` reshape to `[leftProd, rightProd]` before calling `Decomp.inv`?
  **A**: Reduces N-D tensor inversion directly to exact LU-based 2D matrix inversion with zero duplicated solver logic.
- **Q**: Why stop `lobpcgTop1` on the residual instead of on successive values?
  **A**: The residual measures how far `v` is from an eigenvector, which is what the caller needs. Successive values can agree while the vector is still wrong, and a first estimate of zero made the relative comparison stop at once. _Rejected:_ comparing successive values. **RESOLVED**
- **Q**: Why does `hfft2` conjugate its imaginary half before `irfft2`?
  **A**: It applies the same conjugation as `SpectralExt.hfft`, so the two-dimensional forward transform uses the same sign convention as the one-dimensional one. _Rationale:_ one convention across the spectral modules. _Rejected:_ a separate sign for the two-dimensional case. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(tol >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(tol >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/LinearReferenceTest]]
- [[test/Kit/UndefinedArgumentTest]]
