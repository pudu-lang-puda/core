---
type: module
path: "@root/src/Kit/Nn/Layers/Patches.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, layers, patches, conv, pooling]
aliases: [Patches, Kit.Nn.Layers.Patches]
---

# Patches

> `@Kit.Nn.Layers.Patches`: output extents and index geometry for windows over spatial tensors.

## Purpose

Computes the geometry convolution and pooling share. A spatial tensor has shape `[N, C, *spatial]`. Window geometry lists, for every channel plane, output position, and kernel position, the flat index into the row-major input and whether that position is inside the input or padding. One geometry serves convolution im2col (with a mask multiplying padded positions to zero) and pooling.

## Interface

### Signatures

```pudu
export type Window = {
  indices: Array[Int],
  mask: Array[Float64],
  channels: Int,
  positions: Int,
  span: Int,
  spatial: Array[Int],
  inputCount: Int
}

export fn outputExtent(input: Int, kernel: Int, stride: Int, padding: Int, dilation: Int) -> Result[Int, KitError]
export fn windows(shape: &Array[Int], kernel: &Array[Int], stride: &Array[Int], padding: &Array[Int], dilation: &Array[Int]) -> Result[Window, KitError]
```

### Governance

- `shape` must have rank at least three and every spatial list must match the input's spatial rank (`InvalidArgument`).
- Kernel extents must be positive; stride extents positive; padding and dilation non-negative.
- `outputExtent` is `(input + 2 * padding - dilation * (kernel - 1) - 1) / stride + 1`; a non-positive result fails with `ShapeMismatch`.
- `indices` has length `channels * positions * span` ordered `(n, c, outPosition, kernelPosition)`, mapping into the flattened row-major input; a padded position stores index zero.
- `mask` has length `positions * span` ordered `(outPosition, kernelPosition)` with `1.0` when the position lands inside the input and `0.0` when it is padding. Validity does not depend on batch or channel, so the mask broadcasts across them.
- `spatial` holds the output spatial extents; `inputCount` is the flattened input element count.

### Linkage

- **Requires:** [[Shape]], [[Tensor]], [[Error]].
- **Consumed by:** [[Conv]], [[Pool]].

## Algorithm

1. Validate spatial rank and parameters; compute each output extent with `outputExtent`; compute row-major input strides over the spatial axes.
2. Enumerate positions over the output spatial extents; for each, compute the mask row over kernel positions by checking every spatial coordinate `out * stride + k * dilation - padding` lies in `[0, inputExtent)`.
3. Enumerate batch and channel planes; for each output position and kernel position, compute the flat input index as `(n * C + c) * volume + spatialFlat` for valid positions, or zero for padded ones.
4. Return the window with `positions`, `span`, `spatial`, and `inputCount`.

## Negative Logic (Prohibited Paths)

- Do NOT emit out-of-bounds indices for padded positions; use zero and let the mask zero the value and its gradient.
- Do NOT special-case batch or channel in mask computation.
- Do NOT accept zero or negative strides/kernels; refuse them before enumeration.

## Edge Cases

- A window larger than the padded input has no valid position and fails with `ShapeMismatch` through `outputExtent`.
- Padding large enough to cover an output window is allowed; the mask zeroes that window and convolution produces the bias, while pooling refuses an all-padded window.
- Spatial rank one, two, and three all follow the same enumeration.
- An empty batch or channel extent yields empty index lists but valid extents.

## Depth

DEPTH MODERATE. Extent arithmetic, flat index mapping, and mask construction are shared by convolutions and both pooling kinds. Deletion test: both modules would duplicate nested spatial enumeration.

## Grill Log

- **Q:** Why carry the mask separately from indices? **A:** Padding needs a zero value with a zero gradient. _Rationale:_ gathering index zero stays in bounds, and multiplying by a constant zero mask yields both zero value and zero gradient. _Rejected:_ padding tensors with a new recorded op. **RESOLVED**
- **Q:** Why order indices `(n, c, outPosition, kernelPosition)`? **A:** Convolution reshapes and permutes this layout into patch rows; pooling reads it directly as windows. _Rationale:_ one enumeration serves both consumers. _Rejected:_ separate im2col and pooling index builders. **RESOLVED**

## Variants

- Rejected: precomputed column matrices stored in modules; geometry depends on the input shape and indices are cheaper to regenerate than a full expansion.

## Referenced by

[[Conv]] · [[Pool]]
