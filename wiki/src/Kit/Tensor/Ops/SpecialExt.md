---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/SpecialExt.pudu
---

# `Kit.Tensor.Ops.SpecialExt`

Extended special functions, IEEE 754 `nextafter`, summed batched matmul (`addbmm`), inverse Hermitian FFT (`ihfft`), and overlap-add inverse STFT (`istft`).

## Exports

- `igamma`, `igammac`, `mvlgamma`, `polygamma`, `nextafter`
- `addbmm`, `ihfft`, `istft`

## Requires

- `Kit.Core.Numeric.Elementary`: `log`, for the logarithm of the power term in `igamma` and `igammac`, and for `log(pi)` in `mvlgamma`.
- `Kit.Core.Numeric.Gamma`: `logGamma`, for the log-gamma terms of `igamma`, `igammac`, and `mvlgamma`.

## Behaviour

- `ihfft` takes a real rank-1 signal of length `n` and answers the one-sided half of its transform, `n / 2 + 1` entries.

## Grill Log

- **Q**: How does `igamma` maintain full double precision across both small and large `x`?
  **A**: Uses the regularized power series when $x < a + 1$ and Lentz's continued fraction for $Q(a, x)$ when $x \ge a + 1$.
- **Q**: Why does `ihfft` keep only `n / 2 + 1` entries?
  **A**: A real signal's spectrum repeats under conjugation, so its one-sided half determines the rest. A full-length result would not be the one-sided half the name describes. _Rationale:_ the output has the length of a Hermitian half-spectrum. _Rejected:_ the full-length result. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[src/Kit/Core/Numeric/Elementary]]
- [[src/Kit/Core/Numeric/Gamma]]
- [[test/Kit/LinearReferenceTest]]
