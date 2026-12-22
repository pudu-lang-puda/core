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

### Governance

- p-norm pooling reads `Elementary.power`, so an undefined element gives an undefined norm.

## Grill Log

- **Q**: Why does `alphaDropout` use `ALPHA_PRIME = -1.7580993408473768`?
  **A**: Sets dropped activations to the negative saturation value of SELU and applies the exact affine rescaling $(a, b)$ so mean remains 0 and variance remains 1.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(p >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(p >= 0.0)`, `!(p < 1.0)`, `!(p > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/UndefinedArgumentTest]]
