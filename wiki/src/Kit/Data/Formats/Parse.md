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

## Grill Log
- **Q:** How does `inspectParquetBytes` validate untrusted buffers?
  **A:** Checks length >= 12, leading and trailing `PAR1` magic (`[80, 65, 82, 49]`), and non-negative 4-byte little-endian footer length fitting inside `totalBytes - 12`. _Rationale:_ prevents unbounded footer allocation on corrupt files. _Rejected:_ trusting footer length blindly. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[test/Kit/DataTokenizersTest]]
