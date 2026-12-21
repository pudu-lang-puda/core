---
type: module
path: "@root/src/Kit/Safetensors/Format/Header.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, security]
---

# Header

> `@Kit.Safetensors.Format.Header`: bounded Safetensors header types, sharded index metadata, and strict no-gap/no-overlap tiling validator.

## Contract

- `renderHeader(meta)`: writes the interchange header object. It holds one member per tensor, each with `dtype`, `shape`, and `data_offsets`, plus an optional `__metadata__` member of string values. The text is padded with ASCII spaces to a multiple of 8 bytes of UTF-8, so the tensor data that follows stays 8-byte aligned.
- `parseHeader(text)`: the inverse of `renderHeader`. It refuses duplicate tensor names, non-integer extents (shape dimensions and offsets), and malformed `data_offsets` (anything other than a begin and end pair of integers with begin not above end).

## Grill Log
- **Q:** What is the header byte cap?
  **A:** `MAX_HEADER_BYTES = 100_000_000` (100 MB), rejecting oversized headers before allocation. _Rationale:_ prevents DoS OOM on untrusted artifacts. _Rejected:_ unbounded header size. **RESOLVED**
- **Q:** Why is the padding counted in UTF-8 bytes and not characters?
  **A:** Tensor names may hold non-ASCII text, and one character can take several bytes. Padding by characters would leave the header length off a multiple of 8 bytes, so the data section would start unaligned. **RESOLVED**

## Referenced by
[[src/Kit/Safetensors/Schemas/Header]] · [[src/Kit/Safetensors/Codec/Archive]]
