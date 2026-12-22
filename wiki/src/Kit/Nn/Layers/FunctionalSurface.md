---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/FunctionalSurface.pudu
---

# `Kit.Nn.Layers.FunctionalSurface`

Stateless functional convolution, linear, embedding, and CTC wrappers, 2D/3D grid sampling and native normalization helpers, scaled/quantized tensor operations with `const` factory tables, 2D upsampling aliases, linear cross-entropy with options, evaluation fusion helpers, weight memory-format conversion, and stateless `functionalCall`.

## Exports

- `conv1d`, `conv2d`, `conv3d`, `convolution`, `convTbc`, `linear`, `embedding`, `ctcLoss`
- `affineGridGenerator`, `gridSampler2d`, `gridSampler3d`, `nativeBatchNorm`, `nativeGroupNorm`, `nativeLayerNorm`, `nativeChannelShuffle`
- `ScalingAlgorithm`, `ScalingType`, `SwizzleType`, `scaledGroupedMm`, `quantizeTensor`, `quantizeTensorDual`
- `upsamplingBilinear2d`, `upsamplingNearest2d`, `LinearCrossEntropyOptions`, `linearCrossEntropyLoss`, `fuseConvBnEval`, `fuseLinearBnEval`, `convertConv2dWeightMemoryFormat`, `convertConv3dWeightMemoryFormat`, `functionalCall`

## Sampling

`affineGridGenerator` and `gridSampler2d` delegate to the functions of [[GridAndPool]], which answer [[Resample]] under the corner rule. `gridSampler3d` calls `Resample.sample` under the same rule directly. `upsamplingBilinear2d` delegates to `Spatial.interpolateBilinear2d`, which answers `Resample.resize`.

## Grill Log

- **Q**: How do `conv1d`, `conv2d`, `conv3d`, and `convolution` avoid duplicating sliding-window logic?
  **A**: All four delegate to a shared internal `convNd` kernel built on `Kit.Nn.Layers.Patches.windows` and `Kit.Tensor.Ops.Linalg.matmul`. **RESOLVED**
- **Q**: How are `ScalingAlgorithm`, `ScalingType`, and `SwizzleType` dispatched?
  **A**: Each closed enum dispatches through a module-level `const` factory table (`Map[Enum, Spec]`) holding prebuilt scaling and alignment metadata, avoiding per-call match chains. **RESOLVED**
- **Q**: Why does `quantizeTensor` round with `roundEven`?
  **A**: Its codes are rounded onto the integer grid, and a tie goes to the even code, so the rounding has no bias toward one sign. _Rationale:_ the same rule as the other quantizers in the package. _Rejected:_ `round`, which sends every tie away from zero. **RESOLVED**
- **Q**: Why does `functionalCall` live in `Layers` rather than `Modules`?
  **A**: `Layers` sits above `Modules` in `units.toml`, so `FunctionalSurface` can import `Kit.Nn.Modules.Module` directly while keeping the stateless functional API grouped together. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
