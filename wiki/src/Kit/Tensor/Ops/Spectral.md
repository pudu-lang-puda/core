---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Spectral.pudu
---

# `Kit.Tensor.Ops.Spectral`

Frequency grids, spectrum shifts, separable 2D FFT/IFFT, and Blackman, Bartlett, and Kaiser-Bessel window functions.

## Exports

- `fftfreq`, `rfftfreq`, `fftshift`, `ifftshift`
- `fft2`, `ifft2`
- `blackmanWindow`, `bartlettWindow`, `kaiserWindow`

## Grill Log

- **Q**: Why does `kaiserWindow` reuse `Special.I0`?
  **A**: Avoids duplicating the modified Bessel function $I_0$ approximation across modules.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(d > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(d > 0.0)`, `!(beta >= 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[test/Kit/UndefinedArgumentTest]]
