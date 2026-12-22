---
type: module
path: "@root/src/Kit/Metal/Backend/Kernels.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, backend, kernels]
aliases: [MetalKernels]
---

# Kernels

> `@Kit.Metal.Backend.Kernels`: request records and the three kernel tables behind `Metal`: reference, host vector library, and device.

## Purpose

Holds the request records that `Metal` passes to each operation and the three kernel tables behind it. The tables are `REFERENCE`, `HOST`, and `DEVICE`. Each table answers every operation with the same shape. `Metal` selects a table through `EXECUTION_FACTORY`. The backend value and trait stay in [[Metal]].

## Interface

### Exports

- Request types: `BinaryReq`, `UnaryReq`, `MatmulReq`, `SoftmaxReq`, `ReduceReq`, `RmsNormReq`, `LayerNormReq`, `RowNormReq`, `SwigluReq`, `RopeReq`, `AttentionReq`. Each carries `device: Device` and `strict: Bool`.
- `ModeDispatch`: one `Attempt[Req, Tensor]` field per operation: `binary`, `unary`, `matmul`, `softmax`, `reduce`, `rmsNorm`, `layerNorm`, `rowNorm`, `swiglu`, `rope`, `attention`.
- Constants `REFERENCE`, `HOST`, and `DEVICE`, each of type `ModeDispatch`.

## Governance

- The device computes in binary32. Only Float16, BFloat16, and Float32 results run on the device.
- Any other result dtype runs on the host kernels, which compute in binary64. When the backend is strict, the same call is refused with `UnsupportedDType` (AI0201) instead.
- The result dtype is the one the reference operation answers. Division and real-valued functions of integers answer Float64.
- Host results are rounded onto their dtype.
- Shape checks for rotation and attention are shared with `Kit.Compute.Contracts.Reference`.

## Grill Log

- **Q:** Why not compute Float64 on the device in binary32 and label the result Float32?
  **A:** The dtype of an answer would then depend on the hardware. _Rejected._ **RESOLVED**
- **Q:** Why do integers not run on the device?
  **A:** Binary32 holds integers exactly only up to 2^24, so larger integer results would round silently. Integers run on the host kernels. **RESOLVED**
- **Q:** Why is this a separate file?
  **A:** `Metal.pudu` keeps the backend value and trait. This file keeps the kernels. Both stay below 500 lines and each has one responsibility. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Metal/Backend/Metal]], [[src/Kit/Compute/Contracts/Reference]], [[src/Kit/Core/Types/DType]]
- **Consumed by:** [[src/Kit/Metal/Backend/Metal]]

## Referenced by

[[src/Kit/Metal/Backend/Metal]] · [[src/Kit/Metal/_MOC]] · [[src/Kit/Compute/Contracts/Reference]]
