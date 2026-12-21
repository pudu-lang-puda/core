---
type: module
path: "@root/src/Kit/Safetensors/Codec/Archive.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, codec]
---

# Archive

> `@Kit.Safetensors.Codec.Archive`: Safetensors archive writer (8-byte space-padded JSON header) and validated reader.

## Contract

- `payload`: the raw data section, held as `Bytes`.
- `readArchive`: slices each tensor out of the payload by its declared `data_offsets`, never by its position in the header.
- `toBytes` and `fromBytes`: convert a whole archive to and from its binary form in memory.
- `saveFile` writes the binary file: an 8-byte little-endian header length, the header rendered by [[src/Kit/Safetensors/Format/Header]], then the data section. `loadFile` reads that file back.

## Grill Log
- **Q:** Should `writeArchive` pad the JSON header to an 8-byte boundary with ASCII spaces?
  **A:** Yes, matching the Safetensors alignment convention so tensor data begins 8-byte aligned. _Rationale:_ direct compatibility with standard readers. _Rejected:_ unaligned headers. **RESOLVED**
- **Q:** Can the order of entries in the header locate tensor data?
  **A:** No. Writers may list entries in any order, so a tensor's bytes are found only through its declared offsets, and entry order is never used to locate data. **RESOLVED**

## Referenced by
- [[test/Kit/ModelInfraTest]]
- [[src/Kit/Tensor/Storage/Codec]]
- [[test/Kit/StorageCodecTest]]
