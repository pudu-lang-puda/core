---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Spectral3d.pudu
---

# `Kit.Tensor.Ops.Spectral3d`

Separable 3D Fourier transforms (`fftn3d`, `ifftn3d`) and deterministic low-discrepancy quasi-random sequences (`sobolSequence`). `sobolSequence` is the Sobol engine of `Kit.Tensor.Ops.TensorMeta`, unscrambled, over dimensions `1..16`.

## Exports

- `fftn3d`, `ifftn3d`, `sobolSequence`

## Grill Log

- **Q**: How is `fftn3d` decomposed?
  **A**: Applies `Spectral.fft2` on each `[H, W]` slice followed by 1D `Signal.fft` along the `D` axis.
- **Q**: What engine does `sobolSequence` draw from?
  **A**: The Sobol engine of `Kit.Tensor.Ops.TensorMeta` with no scramble and seed zero. It refuses `n < 1`, and it refuses a dimension outside `1..16` through the engine. The points are the first `n` after the origin, in `[0, 1)^dim`. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
