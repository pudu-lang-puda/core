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

## Referenced by

- [[src/Kit/Tensor/README]]
