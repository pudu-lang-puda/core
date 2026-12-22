---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/FunctionalSurface.pudu
---

# `Kit.Nn.Layers.FunctionalSurface`

Stateless functional convolution, linear, embedding, and CTC wrappers, 2D/3D grid sampling and native normalization helpers, scaled/quantized tensor operations with the scaling type read from a `const` factory table, 2D upsampling aliases, linear cross-entropy with options, evaluation fusion helpers, weight memory-format conversion, and stateless `functionalCall`.

## Exports

- `conv1d`, `conv2d`, `conv3d`, `convolution`, `convTbc`, `linear`, `embedding`, `ctcLoss`
- `affineGridGenerator`, `gridSampler2d`, `gridSampler3d`, `nativeBatchNorm`, `nativeGroupNorm`, `nativeLayerNorm`, `nativeChannelShuffle`
- `ScalingAlgorithm`, `ScalingType`, `SwizzleType`, `scaledGroupedMm`, `quantizeTensor`, `quantizeTensorDual`
- `upsamplingBilinear2d`, `upsamplingNearest2d`, `LinearCrossEntropyOptions`, `linearCrossEntropyLoss`, `fuseConvBnEval`, `fuseLinearBnEval`, `convertConv2dWeightMemoryFormat`, `convertConv3dWeightMemoryFormat`, `functionalCall`

## Sampling

`affineGridGenerator` and `gridSampler2d` delegate to the functions of [[GridAndPool]], which answer [[Resample]] under the corner rule. `gridSampler3d` calls `Resample.sample` under the same rule directly. `upsamplingBilinear2d` delegates to `Spatial.interpolateBilinear2d`, which answers `Resample.resize`.

### Governance

- Native normalizations read `Elementary.sqrt` for their inverse standard deviations, and `linearCrossEntropyLoss` reads `Elementary.logSumExp`, so an undefined element gives an undefined statistic or loss.

## Grill Log

- **Q**: How do `conv1d`, `conv2d`, `conv3d`, and `convolution` avoid duplicating sliding-window logic?
  **A**: All four delegate to a shared internal `convNd` kernel built on `Kit.Nn.Layers.Patches.windows` and `Kit.Tensor.Ops.Linalg.matmul`. **RESOLVED**
- **Q**: How are `ScalingAlgorithm`, `ScalingType`, and `SwizzleType` dispatched?
  **A**: `ScalingType` is read from the module-level `const` table `SCALING_DYNAMIC`. `ScalingAlgorithm` and `SwizzleType` are read from the module-level `const` tables `ONE_SCALE` and `ROW_ORDER`, which hold whether a kind is supported. `quantizeTensor` answers only `TensorWise` and `NoSwizzle`, so every other kind is refused before the scaling arithmetic. _Rationale:_ one table lookup per kind, with no branch chain. **RESOLVED**
- **Q**: Why does `quantizeTensor` round with `roundEven`?
  **A**: Its codes are rounded onto the integer grid, and a tie goes to the even code, so the rounding has no bias toward one sign. _Rationale:_ the same rule as the other quantizers in the package. _Rejected:_ `round`, which sends every tie away from zero. **RESOLVED**
- **Q**: Why does `functionalCall` live in `Layers` rather than `Modules`?
  **A**: `Layers` sits above `Modules` in `units.toml`, so `FunctionalSurface` can import `Kit.Nn.Modules.Module` directly while keeping the stateless functional API grouped together. **RESOLVED**

- **Q**: What does `quantizeTensor` refuse?
  **A**: A scale that is not finite or not positive, an element that is not finite, a zero point outside `[-128, 127]`, a granularity other than tensor-wise, and a swizzled layout. The last two are `UnsupportedOperation`, and the others are `InvalidArgument`. _Rationale:_ no code stands for an undefined element, and the codes are written in row order with one scale. **RESOLVED**
- **Q**: How is a negative `ignoreIndex` handled in `linearCrossEntropyLoss`?
  **A**: It is honoured with or without label smoothing. Each row whose class equals `ignoreIndex` is skipped, and the smoothing term is added only when `labelSmoothing` is not zero. _Rationale:_ one path serves every option set, so ignored rows are counted the same way either way. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
