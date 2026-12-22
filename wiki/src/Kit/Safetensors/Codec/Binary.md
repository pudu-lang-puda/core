---
type: module
path: "@root/src/Kit/Safetensors/Codec/Binary.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, codec, binary, deep]
aliases: [Binary, Kit.Safetensors.Codec.Binary]
---

# Binary

> /** @Kit.Safetensors.Codec.Binary — direct binary Safetensors file reader, IEEE-754 F32/BF16 decoders, and zero-copy lane slice loader */

## Purpose

Provides high-throughput native binary I/O for pretrained model checkpoints using `Std.Io.readAllBytes`, `Std.Bytes`, and zero-copy `Std.Lanes.fromBytes`. Reads binary `.safetensors` headers directly from disk, decodes IEEE-754 `F32` and `BF16` byte payloads bit-accurately, and slices contiguous binary64 lane bundles without JSON float parsing overhead.

## Interface

### Signatures

```pudu
export type BinarySafetensors = { headerBytes: Int, headerJson: Str, payload: Bytes, totalBytes: Int }

export fn openSafetensorsFile(path: Str) -> Fallible[BinarySafetensors]
export fn parseHeaderEntries(headerJson: Str) -> Fallible[Array[TensorEntry]]
export fn openFrame(source: &Bytes) -> Fallible[BinarySafetensors]
export fn decodeTensor(payload: &Bytes, entry: &TensorEntry) -> Fallible[Tensor]
export fn decodeTensorFromFrame(frame: &BinarySafetensors, entry: &TensorEntry) -> Fallible[Tensor]
export fn loadSafetensorsFile(path: Str, skipDtypes: &Array[Str]) -> Fallible[Array[(Str, Tensor)]]
export fn decodeBf16Bytes(raw: &Bytes) -> Fallible[Lanes.Lanes]
export fn decodeF16Bytes(raw: &Bytes) -> Fallible[Lanes.Lanes]
export fn decodeF32Bytes(raw: &Bytes) -> Fallible[Lanes.Lanes]
export fn loadLanesSlice(blob: &Bytes, byteOffset: Int, byteLength: Int) -> Fallible[Lanes.Lanes]
export fn loadBinaryFile(path: Str) -> Fallible[Bytes]
export fn sha256FileHex(path: Str) -> Fallible[Str]
```

### Governance

- `openSafetensorsFile` enforces the 8-byte length prefix, the 100 MB `MAX_HEADER_BYTES` ceiling, non-empty JSON object header (`{`), and payload bounds before returning.
- `decodeBf16Bytes` requires `raw.length() % 2 == 0`; `decodeF32Bytes` requires `raw.length() % 4 == 0`.
- `loadLanesSlice` slices `blob` and wraps it zero-copy via `Lanes.fromBytes`, refusing an offset or a length that is not a multiple of eight, and any range outside the blob.
- `openFrame(source)` splits complete file contents into the header and the payload. It applies the same length, header, and bounds checks as `openSafetensorsFile`, so a file read by any path is validated the same way.
- `decodeTensor(payload, entry)` decodes one tensor from a payload by its declared offsets. Archives and files share this function, so both read a tensor through one code path.
- Files are read through `Kit.Core.Platform.Files.readWhole`, whose peak stays near the size of the file.
- Before decoding, the reader verifies that the header offsets tile the data section with no gap and no overlap, and that each tensor's byte span equals its element count times the dtype width. It decodes every dtype that [[src/Kit/Tensor/Storage/Codec]] supports.

### Linkage

- **Requires:** `Std.Bytes`, `Std.Io`, `Std.Lanes`, `Std.Math.Float`, [[Error]], [[Header]], [[src/Kit/Tensor/Storage/Codec]]
- **Consumed by:** Pretrained model loaders and qualification tools

## Algorithm

1. `openSafetensorsFile` reads the file with `Io.readAllBytes`, unpacks the little-endian `u64` header length from the first 8 bytes, slices `[8..8 + headerLen]` into UTF-8 JSON, and slices `[8 + headerLen..end]` as the raw tensor payload.
2. `decodeBf16Bytes` converts each 16-bit little-endian BF16 word into an IEEE-754 binary64 bit pattern (`sign`, 8-bit exponent rebiased from 127 to 1023, 7-bit mantissa shifted into the top of the 52-bit significand) and reconstructs the `Float64` via `Std.Math.Float.fromBits`.
3. `decodeF32Bytes` converts each 32-bit little-endian F32 word into an IEEE-754 binary64 bit pattern (handling zero, subnormal, normal, infinity, and NaN) via `Std.Math.Float.fromBits`.
4. `loadLanesSlice` validates that `byteOffset % 8 == 0` and `byteLength % 8 == 0`, and that `byteOffset + byteLength <= blob.length()`, then returns `Lanes.fromBytes(Bytes.slice(blob, byteOffset, byteOffset + byteLength))`.

## Negative Logic (Prohibited Paths)

- Do NOT accept Safetensors headers exceeding `Headers.MAX_HEADER_BYTES` (100 MB).
- Do NOT truncate unaligned byte buffers in `decodeF32Bytes`, `decodeBf16Bytes`, or `loadLanesSlice`.

## Edge Cases

- Positive and negative zero (`0x0000` / `0x8000` in BF16, `0x00000000` / `0x80000000` in F32) preserve sign bit.
- Subnormal F32 and BF16 inputs normalize cleanly into exact binary64 normal values.

## Depth

DEPTH status DEEP. Eliminates JSON numeric parsing overhead for multi-million-parameter pretrained checkpoints while preserving exact binary Safetensors wire compliance.

## Grill Log

- **Q:** Why use `Std.Math.Float.fromBits` for F32/BF16 decoding instead of `powf`?
  **A:** Bit-level IEEE-754 conversion is exact for every finite, subnormal, signed-zero, infinite, and NaN bit pattern and avoids transcendental `powf` calls per weight. **Status:** RESOLVED

- **Q:** How does `loadLanesSlice` avoid copying float arrays for large models?
  **A:** `Std.Bytes.slice` + `Std.Lanes.fromBytes` wraps raw host-order binary64 bytes directly into `Lanes` without creating an intermediate `Array[Float64]`. **Status:** RESOLVED

- **Q:** How does archive verification avoid holding a large file in memory?
  **A:** `sha256FileHex` delegates to [[src/Kit/Core/Platform/Digest|Digest]], so verifying a large archive does not hold it in memory. **Status:** RESOLVED

## Referenced by

[[Safetensors]]
[[src/Kit/Tensor/Storage/Codec]]
[[src/Kit/Safetensors/Codec/Archive]]
[[test/Kit/StorageCodecTest]]
