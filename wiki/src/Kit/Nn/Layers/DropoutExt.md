---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/DropoutExt.pudu
---

# `Kit.Nn.Layers.DropoutExt`

Channel-wise spatial dropout (`dropout1d`, `dropout2d`, `dropout3d`), SELU-preserving `alphaDropout`, 3D `lpPool3d`, and 3D `maxUnpool3d`.

## Exports

- `dropout1d`, `dropout2d`, `dropout3d`, `alphaDropout`
- `lpPool3d`, `maxUnpool3d`

## Grill Log

- **Q**: Why does `alphaDropout` use `ALPHA_PRIME = -1.7580993408473768`?
  **A**: Sets dropped activations to the negative saturation value of SELU and applies the exact affine rescaling $(a, b)$ so mean remains 0 and variance remains 1.

## Referenced by

- [[src/Kit/Nn/README]]
