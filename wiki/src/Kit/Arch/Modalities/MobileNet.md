---
type: module
path: "@root/src/Kit/Arch/Modalities/MobileNet.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, modalities, mobilenet, deep]
aliases: [MobileNet, Kit.Arch.Modalities.MobileNet]
---

# MobileNet

> /** @Kit.Arch.Modalities.MobileNet — 4D NCHW MobileNetV2 image preprocessing, grouped/depthwise Conv2D, eval BatchNorm2D, ReLU6, inverted residual blocks, and classification */

## Purpose

Implements the complete 4D `[N, C, H, W]` MobileNetV2 convolutional image classifier matching pretrained ImageNet-1k checkpoints (`tf_padding`, `layer_norm_eps = 1e-3`, `relu6`, 16 inverted residual stages, 1001-class classifier head), together with deterministic RGB preprocessing and intermediate feature-map extraction for numerical qualification.

## Interface

### Signatures

```pudu
export type MobileNetOutput = { stemOut: Tensor, stageFeatures: Array[Tensor], pooled: Tensor, logits: Tensor, top1Class: Int, top5Classes: Array[Int] }

export fn preprocessRgb(rgbU8: &Array[Float64], height: Int, width: Int, rescaleFactor: Float64, mean: &Array[Float64], std: &Array[Float64]) -> Result[Tensor, KitError]
export fn conv2dNchw(input: &Tensor, weight: &Tensor, stride: Int, groups: Int, tfPadding: Bool) -> Result[Tensor, KitError]
export fn batchNorm2dEval(input: &Tensor, weight: &Tensor, bias: &Tensor, runningMean: &Tensor, runningVar: &Tensor, eps: Float64) -> Result[Tensor, KitError]
export fn relu6Tensor(input: &Tensor) -> Result[Tensor, KitError]
export fn globalAvgPool2d(input: &Tensor) -> Result[Tensor, KitError]
export fn forward(weights: &Store, input: &Tensor, eps: Float64) -> Result[MobileNetOutput, KitError]
```

### Governance

- `conv2dNchw` supports `groups = 1` (standard & pointwise `1x1` convolutions) and `groups = inChannels` (depthwise `3x3` convolutions), with exact `tf_padding` asymmetric `SAME` padding for `stride = 2` (`padTop = (k - 1) / 2` adjusted by `(out - 1) * stride + k - in`, placing extra pixel on bottom/right).
- `batchNorm2dEval` applies per-channel `(x - mean) / sqrt(var + eps) * weight + bias` in evaluation mode. It refuses an input that is not shaped `[1, C, H, W]`, and any of the four parameters that does not have `C` elements, with `ShapeMismatch`.
- `forward` validates rank-4 `[1, 3, H, W]` inputs and executes the exact stem, 16 inverted residual layers (`layer.0`..`layer.15`), `conv_1x1`, global average pooling, and linear classifier.

### Linkage

- **Requires:** `Std.Math.Float`, `Std.Option`, [[Error]], [[DType]], [[Store]], [[Elementwise]], [[Linalg]], [[Tensor]]
- **Consumed by:** Pretrained vision qualification tests and classification pipelines

## Algorithm

1. `preprocessRgb` converts HWC `[0..255]` RGB values to NCHW `[1, 3, H, W]` via `(pixel * rescaleFactor - mean[c]) / std[c]`.
2. `conv2dNchw` computes output spatial dimensions (`ceil(in / stride)` for `tf_padding`), applies `SAME` padding bounds, and uses direct `1x1` matrix multiplication for pointwise convolutions and tight spatial loops for `3x3` standard/depthwise convolutions.
3. `forward` runs `conv_stem` (`first_conv` stride 2 -> `conv_3x3` depthwise stride 1 -> `reduce_1x1`), layers `0..15` with their exact MobileNetV2 strides `[2, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1]` and residual skip connections whenever `stride == 1 && inCh == outCh`, `conv_1x1`, `globalAvgPool2d`, and `classifier`.

## Negative Logic (Prohibited Paths)

- Do NOT substitute symmetric `padding=1` when `tfPadding = true` and `stride = 2` on even spatial sizes (that shifts feature maps by 1 pixel and breaks numerical parity).
- Do NOT ignore `running_mean` / `running_var` in `batchNorm2dEval`.

## Edge Cases

- `1x1` pointwise convolutions use zero padding regardless of `tfPadding` and execute via `Linalg.matmul` for speed.
- Ties in `top5Classes` break deterministically by lowest class index.

## Depth

DEPTH status DEEP. Provides genuine 4D NCHW convolutional execution capable of reproducing pretrained MobileNetV2 logits to float32 precision.

## Grill Log

- **Q:** Why use `Linalg.matmul` for `1x1` pointwise convolutions inside `conv2dNchw`?
  **A:** `1x1` convolutions dominate MobileNetV2's FLOPs; reshaping `[C_in, H*W]` and multiplying by `[C_out, C_in]` via `Std.Lanes` matmul is dramatically faster than nested scalar loops while producing identical arithmetic. **Status:** RESOLVED

- **Q:** How does `tf_padding` work for `3x3` stride-2 convolutions on even dimensions like `224x224`?
  **A:** `out = ceil(in / 2) = 112`, total padding `= max((112 - 1) * 2 + 3 - 224, 0) = 1`, so `padTop = 0, padBottom = 1, padLeft = 0, padRight = 1`. **Status:** RESOLVED

## Referenced by

[[Arch]]
