---
type: module
unit: tensor
tier: Storage
module: Kit.Tensor.Storage.Codec
tags: [module, tensor, storage, codec]
---

# Kit.Tensor.Storage.Codec

One table of exact little-endian bit layouts for every storage dtype. Physical storage and the interchange archives both encode and decode lanes through this module, so each dtype has a single bit layout in the codebase.

## Contract

- `encode(lanes, dtype) -> Result[Bytes, KitError]`: writes every lane little-endian at the native width of `dtype`, exactly. The output holds `count * width` bytes.
- `decode(bytes, dtype) -> Result[Lanes, KitError]`: the exact inverse of `encode`. A byte length that is not a multiple of the width is refused with `CorruptArtifact`.
- `codecs`: a `const` factory table keyed by `DType`, holding one prebuilt codec per dtype. Each codec pairs a bit writer with a bit reader, and its width is fixed when the table is built. No call re-derives a dtype's width.
- Supported dtypes: `Bool` (1 B), `Int8` to `Int64` (1, 2, 4, 8 B), `UInt8` to `UInt64` (1, 2, 4, 8 B), `Float16` and `BFloat16` (2 B), `Float32` (4 B), `Float64` (8 B).
- `Complex64` and `Complex128` are refused with `UnsupportedDType`.

### Invariants

- Subnormals, signed zero, infinities, and NaN survive an encode and decode round trip with their bit patterns intact.
- A lane value outside the dtype's value set is rounded onto that set before its bits are written, so a decoded value is the rounded value, not the original.
- An `Int64` or `UInt64` value with magnitude above 2^53 cannot be held exactly in a binary64 lane. Decoding such a value is refused with `CorruptArtifact` and is never rounded (see the Grill Log).

## Grill Log

- **Q:** Why does no codec exist for `Complex64` or `Complex128`?
  **A:** A lane holds one real number, so a complex element cannot be represented in it. Encoding or decoding a complex dtype is refused with `UnsupportedDType`; a complex tensor is stored as its real and imaginary parts, each a real tensor. **RESOLVED**

- **Q:** Why refuse a 64-bit integer beyond 2^53 on decode instead of rounding it?
  **A:** A binary64 lane keeps 53 bits of significand, so a larger integer would be rounded without notice and the stored value would change silently. Refusing with `CorruptArtifact` keeps the decoded value equal to the stored one. **RESOLVED**

- **Q:** Why one codec for storage and archives?
  **A:** Separate encoders could round or range-check the same dtype differently, so one table is the single source of the bit layouts used by [[src/Kit/Tensor/Storage/Physical]], [[src/Kit/Safetensors/Codec/Archive]], and [[src/Kit/Safetensors/Codec/Binary]]. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Core/Types/DType]], [[src/Kit/Core/Errors/Error]], `Std.Lanes`, `Std.Bytes`
- **Consumed by:** [[src/Kit/Tensor/Storage/Physical]], [[src/Kit/Safetensors/Codec/Archive]], [[src/Kit/Safetensors/Codec/Binary]]

## Referenced by

- [[src/Kit/Tensor/_MOC]]
- [[src/Kit/Tensor/Storage/Physical]]
- [[src/Kit/Safetensors/Codec/Archive]]
- [[src/Kit/Safetensors/Codec/Binary]]
- [[test/Kit/StorageCodecTest]]
