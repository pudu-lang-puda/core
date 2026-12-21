---
type: module
path: "@root/src/Kit/Tensor/Ops/QuantSurface.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, quantization, pooling, batchnorm]
aliases: [QuantSurface, Tensor Quantization Surface]
---

# QuantSurface

> `@Kit.Tensor.Ops.QuantSurface`: Portable affine per-tensor and per-channel quantization, fake-quantization observers, quantized tensor accessors, and quantized batch normalization and max-pooling kernels.

## Purpose

Provides tensor-level affine quantization primitives (`QuantizedTensor`, `quantizePerTensor`, `quantizePerTensorDynamic`, `quantizePerChannel`), quantization-aware simulation (`fakeQuantizePerTensorAffine`, `fakeQuantizePerChannelAffine`, `fusedMovingAvgObsFakeQuant`, `chooseQparamsOptimized`), quantized metadata accessors (`intRepr`, `qScale`, `qZeroPoint`, `qPerChannelAxis`, `qPerChannelScales`, `qPerChannelZeroPoints`, `emptyQuantized`), and quantized layer kernels (`quantizedBatchNorm`, `quantizedMaxPool1d`, `quantizedMaxPool2d`, `quantizedMaxPool3d`).

## Interface

### Signatures

```pudu
export type QuantizedTensor = {
  intValues: Tensor,
  scale: Float64,
  zeroPoint: Int,
  perChannel: Bool,
  axis: Int,
  scales: Array[Float64],
  zeroPoints: Array[Int]
}

export fn quantizePerTensor(x: &Tensor, scale: Float64, zeroPoint: Int, dtype: DType) -> Result[QuantizedTensor, KitError]
export fn quantizePerTensorDynamic(x: &Tensor, dtype: DType, reduceRange: Bool) -> Result[QuantizedTensor, KitError]
export fn quantizePerChannel(x: &Tensor, scales: &Array[Float64], zeroPoints: &Array[Int], axis: Int, dtype: DType) -> Result[QuantizedTensor, KitError]
export fn fakeQuantizePerTensorAffine(x: &Tensor, scale: Float64, zeroPoint: Int, quantMin: Int, quantMax: Int) -> Result[Tensor, KitError]
export fn fakeQuantizePerChannelAffine(x: &Tensor, scales: &Array[Float64], zeroPoints: &Array[Int], axis: Int, quantMin: Int, quantMax: Int) -> Result[Tensor, KitError]
export fn fusedMovingAvgObsFakeQuant(x: &Tensor, runningMin: Float64, runningMax: Float64, averagingConst: Float64, quantMin: Int, quantMax: Int) -> Result[(Tensor, Float64, Float64), KitError]
export fn chooseQparamsOptimized(x: &Tensor, numel: Int, nBins: Int, ratio: Float64, bitWidth: Int) -> Result[(Float64, Int), KitError]

export fn intRepr(q: &QuantizedTensor) -> Tensor
export fn qScale(q: &QuantizedTensor) -> Float64
export fn qZeroPoint(q: &QuantizedTensor) -> Int
export fn qPerChannelAxis(q: &QuantizedTensor) -> Int
export fn qPerChannelScales(q: &QuantizedTensor) -> Array[Float64]
export fn qPerChannelZeroPoints(q: &QuantizedTensor) -> Array[Int]
export fn emptyQuantized(shape: &Array[Int], scale: Float64, zeroPoint: Int, dtype: DType) -> Result[QuantizedTensor, KitError]

export fn quantizedBatchNorm(qx: &QuantizedTensor, weight: &Tensor, bias: &Tensor, mean: &Tensor, variance: &Tensor, eps: Float64, outScale: Float64, outZeroPoint: Int) -> Result[QuantizedTensor, KitError]
export fn quantizedMaxPool1d(qx: &QuantizedTensor, kernelSize: Int, stride: Int, padding: Int) -> Result[QuantizedTensor, KitError]
export fn quantizedMaxPool2d(qx: &QuantizedTensor, kernelH: Int, kernelW: Int, strideH: Int, strideW: Int, padH: Int, padW: Int) -> Result[QuantizedTensor, KitError]
export fn quantizedMaxPool3d(qx: &QuantizedTensor, kernelD: Int, kernelH: Int, kernelW: Int, strideD: Int, strideH: Int, strideW: Int, padD: Int, padH: Int, padW: Int) -> Result[QuantizedTensor, KitError]
```

### Governance

- Lives in `tensor` tier `Ops`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.Storage.*`, and `Kit.Tensor.Construct.*`.
- Quantized dtype integer bounds (`Int8`, `UInt8`, `Int16`, `Int32`) are looked up from a module-level `const` table `Q_BOUNDS` rather than an if-ladder or match chain.
- All scale inputs are validated to be finite and strictly positive (`> 0.0`).

### Linkage

- **Requires:** `Std.Math.Float`, `Std.Option`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Storage.Tensor`.

## Negative Logic (Prohibited Paths)

- Never accept non-positive or non-finite quantization scales.
- Never accept floating-point or boolean dtypes as quantized integer storage dtypes.
- Never accept `quantMin > quantMax` in fake-quantization or invalid kernel/stride/padding parameters in quantized pooling.

## Depth

DEPTH DEEP. Full affine per-tensor and per-channel quantization, observer-backed fake quantization, parameter search, and quantized normalization/pooling operators.

## Grill Log

- **Q:** How should quantized integer range bounds be resolved for target dtypes?
  **A:** Use a module-level `const Q_BOUNDS: Map[DType, QRange]` covering `Int8`, `UInt8`, `Int16`, and `Int32`, returning `InvalidArgument` for any dtype not present in the table. _Rationale:_ satisfies the `const` table law and prevents silent quantization into floating-point dtypes. _Rejected:_ branching per `DType` variant. **RESOLVED**
- **Q:** Should `quantizedMaxPool1d`/`2d`/`3d` dequantize before pooling or pool directly on `intValues`?
  **A:** Pool directly on `intValues` and preserve all quantization metadata (`scale`, `zeroPoint`, `perChannel`, `axis`, `scales`, `zeroPoints`). _Rationale:_ because `scale > 0.0`, affine dequantization is strictly order-preserving, so max over integer codes is exact and avoids rounding drift. _Rejected:_ dequantizing and re-quantizing. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
