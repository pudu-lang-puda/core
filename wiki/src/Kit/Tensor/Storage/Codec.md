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

- `encode(lanes, dtype) -> Fallible[Bytes]`: writes every lane little-endian at the native width of `dtype`, exactly. The output holds `count * width` bytes.
- `decode(bytes, dtype) -> Fallible[Lanes]`: the exact inverse of `encode`. A byte length that is not a multiple of the width is refused with `CorruptArtifact`.
- `CELLS`: a `const` table keyed by `DType` for whole dtypes. Each cell pairs a bit writer with a bit reader, and its width is fixed when the table is built.
- `LAYOUTS`: a `const` table keyed by `DType` for floating dtypes narrower than a lane (`Float16`, `BFloat16`, `Float32`). Each layout holds the field widths and the two scale factors. No call re-derives a dtype's width.
- Supported dtypes: `Bool` (1 B), `Int8` to `Int64` (1, 2, 4, 8 B), `UInt8` to `UInt64` (1, 2, 4, 8 B), `Float16` and `BFloat16` (2 B), `Float32` (4 B), `Float64` (8 B).
- `Complex64` and `Complex128` are refused with `UnsupportedDType`.

### Invariants

- Subnormals, signed zero, infinities, and NaN survive an encode and decode round trip with their bit patterns intact.
- A lane value outside the dtype's value set is rounded onto that set before its bits are written, so a decoded value is the rounded value, not the original.
- An `Int64` or `UInt64` value with magnitude above 2^53 cannot be held exactly in a binary64 lane. Decoding such a value is refused with `CorruptArtifact` and is never rounded (see the Grill Log).

## Packing

- Bytes move as 64-bit words. The last word is filled with zeros when the byte count is not a multiple of eight, and the output is cut to the exact byte count.
- `encode` rounds all lanes at once with `Rounding.roundLanes` before packing, so every floating element already lies on the dtype's value set. Its bits are then moved into the layout. The exponent moves between formats by one exact multiplication with a power of two, `down` when narrowing and `up` when widening. Subnormals are covered by the same multiplication, because they become binary64 subnormals and stay exact.
- Floating dtypes use their own loops in `encodeFloats` and `decodeFloats`. Whole dtypes use the cell of their `CELLS` entry.

## Grill Log

- **Q:** Why do floating dtypes have loops of their own, rather than a cell in `CELLS`?
  **A:** Their conversion is a call with scalar arguments only, so it needs no frame of its own. A function held in the table needs one per element. Measured in a native build on an M1, per 1,048,576 elements: Float32 write takes 850 ms with byte-wise loops and 122 ms with this design, and read takes 309 ms and 76 ms. _Rationale:_ the element loop stays free of per-element frames. _Rejected:_ holding the conversion as a function in `CELLS`, which costs a frame per element. **RESOLVED**

- **Q:** Why does no codec exist for `Complex64` or `Complex128`?
  **A:** A lane holds one real number, so a complex element cannot be represented in it. Encoding or decoding a complex dtype is refused with `UnsupportedDType`; a complex tensor is stored as its real and imaginary parts, each a real tensor. **RESOLVED**

- **Q:** Why refuse a 64-bit integer beyond 2^53 on decode instead of rounding it?
  **A:** A binary64 lane keeps 53 bits of significand, so a larger integer would be rounded without notice and the stored value would change silently. Refusing with `CorruptArtifact` keeps the decoded value equal to the stored one. **RESOLVED**

- **Q:** Why one codec for storage and archives?
  **A:** Separate encoders could round or range-check the same dtype differently, so one table is the single source of the bit layouts used by [[src/Kit/Tensor/Storage/Physical]], [[src/Kit/Safetensors/Codec/Archive]], and [[src/Kit/Safetensors/Codec/Binary]]. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Core/Types/DType]], [[src/Kit/Core/Errors/Error]], [[src/Kit/Core/Numeric/Rounding]], [[src/Kit/Core/Numeric/Precision]], `Std.Lanes`, `Std.Bytes`
- **Consumed by:** [[src/Kit/Tensor/Storage/Physical]], [[src/Kit/Safetensors/Codec/Archive]], [[src/Kit/Safetensors/Codec/Binary]]

## Referenced by

- [[src/Kit/Tensor/_MOC]]
- [[src/Kit/Tensor/Storage/Physical]]
- [[src/Kit/Safetensors/Codec/Archive]]
- [[src/Kit/Safetensors/Codec/Binary]]
- [[test/Kit/StorageCodecTest]]
- [[test/Kit/RoundingReferenceTest]]
