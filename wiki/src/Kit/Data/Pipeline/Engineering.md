---
type: module
path: "@root/src/Kit/Data/Pipeline/Engineering.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, quality, dedup, lineage, feature-store]
---

# Engineering (Data)

> `@Kit.Data.Pipeline.Engineering`: Native data engineering coding primitives — exact deduplication (`deduplicateTexts`), dataset quality auditing (`auditQuality`), cryptographic-style FNV-1a lineage records (`recordLineage`), and versioned `FeatureStore`.

## Grill Log
- **Q:** How does `recordLineage` guarantee tamper-evident dataset provenance across transforms?
  **A:** Chains parent checksums, transform name, and output row count through `Kit.Data.Formats.Parse.checksumFnv64` so any upstream edit or row mutation produces a distinct lineage digest. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[examples/Project1ScratchLlm]]
