---
type: module
unit: tensor
tier: Storage
module: Kit.Tensor.Storage.Physical
tags: [module, tensor, storage, physical]
---

# Kit.Tensor.Storage.Physical

Compact byte-packed physical storage (`PhysicalBuffer`) separating logical tensor dtype from host `binary64` lanes.

## Contract

- `PhysicalBuffer`: `{ dtype: DType, shape: Array[Int], count: Int, bytes: Bytes }`.
- `pack(tensor)`: encodes tensor values into exact native-width little-endian bytes (`Float64`: 8 B, `Float32`: 4 B, `BFloat16`: 2 B, `Float16`: 2 B, `Int32`/`UInt32`: 4 B, `Int16`/`UInt16`: 2 B, `Int8`/`UInt8`/`Bool`: 1 B).
- `unpack(buf)`: decodes `PhysicalBuffer` back to a Pudu `Tensor` with exact dtype preservation.
- `compressionRatio(buf)`: returns `hostLaneBytes / physicalBytes` (e.g., `2.0` for `Float32`, `4.0` for `Float16`/`BFloat16`, `8.0` for `Int8`).

## Grill Log

- **Q:** Why keep `PhysicalBuffer` alongside `Tensor` rather than replacing `Tensor.data`?
  **A:** Resolved — Keeping `Tensor.data: Lanes.Lanes` preserves zero-overhead SIMD lane operations on CPU while `PhysicalBuffer` provides exact native-width storage for checkpoints, IPC, and device transfers.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Tensor/Storage/Tensor]]
