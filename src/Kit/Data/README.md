# `Kit.Data`

**Layer 6 — Data & Tokenization** · `Requires: core, random, tensor`

> Zero-copy index-view datasets, streaming shuffle reservoirs, columnar tables, format parsers, and dataset engineering pipelines.

## Formulation

A `Dataset` represents views via an index permutation $\pi : \{0, \dots, m-1\} \to \{0, \dots, n-1\}$ over immutable backing samples, avoiding tensor copies during `shuffle`, `filter`, and `split`.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Formats` | `Parse` | CSV, JSONL, Parquet `PAR1` inspection, FNV-1a 64-bit checksums |
| `Table` | `Columnar` | Typed columnar buffers, validity bitmaps, offset-indexed strings |
| `Schemas` | `Loader` | Validation schemas for `LoaderConfig` |
| `Loader` | `Dataset` | `Dataset`, `StreamingDataset`, Fisher–Yates shuffle, batch collation, image transforms |
| `Pipeline` | `Engineering` | Exact deduplication, `auditQuality`, chained `recordLineage`, versioned `FeatureStore` |
