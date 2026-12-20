---
type: moc
path: "@root/src/Kit/Data"
tags: [moc, data]
---

# Data unit

Layer 6 data pipeline in four tiers: Formats, Table, Schemas, Loader.

- [[Formats/Parse]]: CSV, JSONL, FNV-1a integrity checksums, and Parquet magic/footer inspection.
- [[Table/Columnar]]: Columnar tables with validity bitmaps and string offset buffers.
- [[Schemas/Loader]]: Dedicated validation schema for `LoaderConfig`.
- [[Loader/Dataset]]: Index-view datasets, seeded Fisher-Yates shuffle, split, filter, batch collation, and image preprocessing.
