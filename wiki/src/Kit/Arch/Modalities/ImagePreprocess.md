---
type: module
path: "@root/src/Kit/Arch/Modalities/ImagePreprocess.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, modalities, vision, preprocess, deep]
aliases: [ImagePreprocess, Kit.Arch.Modalities.ImagePreprocess]
---

# ImagePreprocess

> /** @Kit.Arch.Modalities.ImagePreprocess — deterministic RGB bilinear resize, center crop, rescaling, normalization, and NCHW layout conversion */

## Purpose

Implements the complete image preprocessing contract for pretrained vision classifiers (`shortest_edge` aspect-preserving bilinear resize, center crop, pixel rescaling, per-channel normalization, and NCHW `[1, 3, H, W]` tensor conversion).

## Interface

### Signatures

```pudu
export fn preprocessRgb(rgbU8: &Array[Float64], height: Int, width: Int, rescaleFactor: Float64, mean: &Array[Float64], std: &Array[Float64]) -> Result[Tensor, KitError]
export fn resizeBilinearRgb(rgb: &Array[Float64], srcH: Int, srcW: Int, dstH: Int, dstW: Int) -> Result[Array[Float64], KitError]
export fn centerCropRgb(rgb: &Array[Float64], srcH: Int, srcW: Int, cropH: Int, cropW: Int) -> Result[Array[Float64], KitError]
export fn preprocessShortestEdgeCrop(rgbU8: &Array[Float64], srcH: Int, srcW: Int, shortestEdge: Int, cropH: Int, cropW: Int, rescaleFactor: Float64, mean: &Array[Float64], std: &Array[Float64]) -> Result[Tensor, KitError]
```

### Governance

- Validates positive source/target dimensions, `H * W * 3` RGB buffer length, crop bounds `<= source`, and 3-channel `mean`/`std`.
- `preprocessShortestEdgeCrop` refuses a source, shortest-edge, or crop extent that is not positive with `InvalidArgument`, before it computes the resize.

### Linkage

- **Requires:** `Std.Math.Float`, `Std.Option`, [[Error]], [[DType]], [[Tensor]]
- **Consumed by:** [[MobileNet]] and vision qualification pipelines

## Algorithm

1. `resizeBilinearRgb` maps output pixel centers `(y + 0.5) * srcH / dstH - 0.5` into source coordinates and interpolates the four surrounding pixels per RGB channel.
2. `centerCropRgb` extracts `[top..top+cropH, left..left+cropW]` where `top = (srcH - cropH) / 2` and `left = (srcW - cropW) / 2`.
3. `preprocessRgb` converts HWC pixels into `[1, 3, H, W]` NCHW via `(pixel * rescaleFactor - mean[c]) / std[c]`.

## Negative Logic (Prohibited Paths)

- Do NOT accept non-3-channel `mean`/`std` or crop dimensions larger than the resized image.

## Edge Cases

- Square inputs with `shortestEdge == srcH == srcW` preserve exact dimensions without distortion.

## Depth

DEPTH status DEEP. Separates deterministic image preprocessing from convolutional network execution so each file stays cohesive and below 500 lines.

## Grill Log

- **Q:** Why split `ImagePreprocess` out of `MobileNet`?
  **A:** Image resizing, center cropping, and channel normalization are shared across vision architectures (MobileNetV2, ResNet, ViT, CLIP) and splitting keeps `MobileNet.pudu` well below the 500-line ceiling. **Status:** RESOLVED

## Referenced by

[[MobileNet]]
