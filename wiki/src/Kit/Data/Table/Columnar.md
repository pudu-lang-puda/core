---
type: module
path: "@root/src/Kit/Data/Table/Columnar.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, columnar, table]
---

# Columnar

> `@Kit.Data.Table.Columnar`: columnar numeric and string arrays with bit-packed validity bitmaps and string offset buffers.

## Interface
- `FloatColumn`, `StringColumn`, `ColumnarTable` (`derives Show, Ord, Encode, Decode`).
- `floatColumn(name, values)`, `stringColumn(name, values)`, `isValidAt(bitmap, idx)`, `nullCount(bitmap, length)`, `stringAt(col, idx)`, `selectFloatRows(col, indices)`.

## Grill Log
- **Q:** How is nullability represented in `FloatColumn` and `StringColumn`?
  **A:** LSB-first bit-packed `validity: Array[Int]` (1 byte per 8 rows, bit = 1 for valid, 0 for null) plus monotonic `offsets` for variable-length strings. _Rationale:_ matches standard columnar zero-copy memory layout. _Rejected:_ boxing every element in `Option`. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[test/Kit/DataTokenizersTest]]
