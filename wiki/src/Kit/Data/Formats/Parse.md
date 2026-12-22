---
type: module
path: "@root/src/Kit/Data/Formats/Parse.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, formats, csv, jsonl, parquet]
---

# Parse

> `@Kit.Data.Formats.Parse`: CSV, JSONL, FNV-1a integrity checksums, and Parquet header/footer inspection.

## Interface
- `CsvTable`, `ParquetHeader` (`derives Show, Ord, Encode, Decode`).
- `parseCsv(text, hasHeader)`, `parseJsonl(text)`, `checksumFnv64(text)`, `inspectParquetBytes(bytes)`.
- `checksumFnv64(text)` answers `Kit.Core.Numeric.Hash.fnv64(text)`: the 64-bit FNV-1a digest of the text's UTF-8 bytes. The digest is defined once in core and read here.

## Grill Log
- **Q:** Why does `checksumFnv64` delegate to core instead of hashing here?
  **A:** The inference unit routes requests with the same digest, and neither unit may import the other, so the digest lives in core and this module reads it. _Rationale:_ one definition for the checksum and the routing bucket. _Rejected:_ a private copy in `Parse`. **RESOLVED**
- **Q:** How does `inspectParquetBytes` validate untrusted buffers?
  **A:** Checks length >= 12, leading and trailing `PAR1` magic (`[80, 65, 82, 49]`), and non-negative 4-byte little-endian footer length fitting inside `totalBytes - 12`. _Rationale:_ prevents unbounded footer allocation on corrupt files. _Rejected:_ trusting footer length blindly. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[test/Kit/DataTokenizersTest]]
