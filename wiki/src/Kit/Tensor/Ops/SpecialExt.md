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

## Grill Log

- **Q**: How does `igamma` maintain full double precision across both small and large `x`?
  **A**: Uses the regularized power series when $x < a + 1$ and Lentz's continued fraction for $Q(a, x)$ when $x \ge a + 1$.

## Referenced by

- [[src/Kit/Tensor/README]]
