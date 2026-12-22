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
- **Q**: Why is the imaginary half conjugated first in `hfft`?
  **A**: The forward Hermitian transform is the inverse transform with the opposite sign in its exponent. `hfft` therefore conjugates its imaginary half and then runs `irfft`, so one inverse kernel serves both directions. _Rationale:_ one kernel for both directions. _Rejected:_ a second kernel with the opposite sign. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/LinearReferenceTest]]
