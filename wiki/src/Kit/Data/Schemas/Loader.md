---
type: module
path: "@root/src/Kit/Data/Schemas/Loader.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, schemas, validation]
---

# Loader (Schemas)

> `@Kit.Data.Schemas.Loader`: `LoaderConfig` and its dedicated validation schema.

## Interface
- `LoaderConfig = { batchSize: Int, shuffle: Bool, dropLast: Bool, seed: Int }` (`derives Show, Ord, Encode, Decode`).
- `loaderConfigSchema()`, `validateLoaderConfig(config)`, `enforceLoaderConfig(config)`.

## Grill Log
- **Q:** What is the valid range for `batchSize`?
  **A:** Positive integer `[1, 1048576]`. _Rationale:_ prevents zero-division and unbounded batch allocation. _Rejected:_ allowing 0. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[src/Kit/Data/Loader/Dataset]]
