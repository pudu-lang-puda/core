---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Spectral3d.pudu
---

# `Kit.Tensor.Ops.Spectral3d`

Separable 3D Fourier transforms (`fftn3d`, `ifftn3d`) and deterministic low-discrepancy quasi-random sequences (`sobolSequence`).

## Exports

- `fftn3d`, `ifftn3d`, `sobolSequence`

## Grill Log

- **Q**: How is `fftn3d` decomposed?
  **A**: Applies `Spectral.fft2` on each `[H, W]` slice followed by 1D `Signal.fft` along the `D` axis.

## Referenced by

- [[src/Kit/Tensor/README]]
