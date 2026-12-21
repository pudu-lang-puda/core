---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/SpectralExt.pudu
---

# `Kit.Tensor.Ops.SpectralExt`

Extended spectral transforms: `irfft`, `rfft2`, `irfft2`, `hfft`, and convenience `hannWindow` / `hammingWindow` constructors.

## Exports

- `irfft`, `rfft2`, `irfft2`, `hfft`
- `hannWindow`, `hammingWindow`

## Grill Log

- **Q**: How does `irfft2` reconstruct the conjugate-symmetric second half?
  **A**: Mirrors each frequency bin $(r, c)$ to $((-r) \bmod R, C - c)$ with negated imaginary part before invoking `Spectral.ifft2`.

## Referenced by

- [[src/Kit/Tensor/README]]
