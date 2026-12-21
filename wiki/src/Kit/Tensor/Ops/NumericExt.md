---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/NumericExt.pudu
---

# `Kit.Tensor.Ops.NumericExt`

Extended numeric utilities: angle conversions, half-sided clamps, floor division, running log-sum-exp, trapezoidal integration, numerical gradients, GCD/LCM, signed infinity masks, bucketization, and pairwise combinations.

## Exports

- `deg2rad`, `rad2deg`, `clampMin`, `clampMax`, `floorDivide`
- `logcumsumexp`, `trapezoid`, `cumulativeTrapezoid`, `gradient1d`
- `gcd`, `lcm`, `isposinf`, `isneginf`, `bucketize`, `combinations2`

## Grill Log

- **Q**: Why does `gradient1d` use 2nd-order central differences in the interior?
  **A**: Halves truncation error from $O(\Delta x)$ to $O(\Delta x^2)$ for interior samples while remaining exact for linear functions at the boundaries.

## Referenced by

- [[src/Kit/Tensor/README]]
