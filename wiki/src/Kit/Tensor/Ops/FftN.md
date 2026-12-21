---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/FftN.pudu
---

# `Kit.Tensor.Ops.FftN`

Rank-dispatched N-dimensional Fourier transforms: `fftn` and `ifftn` over ranks 1, 2, and 3, plus real and Hermitian transforms `rfftn`, `irfftn`, `hfftn`, and `ihfftn` over ranks 1 and 2.

## Exports

- `fftn`, `ifftn`, `rfftn`, `irfftn`, `hfftn`, `ihfftn`

## Grill Log

- **Q**: How does `fftn` / `ifftn` avoid duplicating 1D, 2D, and 3D transform kernels?
  **A**: Rank 1 delegates to `Signal.fft`/`Signal.ifft`, rank 2 to `Spectral.fft2`/`Spectral.ifft2`, and rank 3 to `Spectral3d.fftn3d`/`Spectral3d.ifftn3d`.
- **Q**: What shape does `rfftn` return for rank-1 and rank-2 inputs?
  **A**: Both return the one-sided last-axis spectrum (`[n / 2 + 1]` for rank 1 and `[rows, cols / 2 + 1]` for rank 2), matching `irfftn` and `ihfftn`.

## Referenced by

- [[src/Kit/Tensor/README]]
