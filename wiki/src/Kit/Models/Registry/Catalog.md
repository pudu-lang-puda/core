---
type: module
path: "@root/src/Kit/Models/Registry/Catalog.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, registry, catalog]
---

# Catalog

> `@Kit.Models.Registry.Catalog`: pinned model artifact catalog, key renaming, and tied-weight resolution.

## Grill Log
- **Q:** How are tied weights (e.g., `lm_head.weight` sharing `embed_tokens.weight`) handled during weight loading?
  **A:** `remapStore` applies `WeightRename` mappings and copies declared tied source tensors to target keys when absent. _Rationale:_ matches pretrained checkpoint conventions without duplicate storage on disk. _Rejected:_ failing on missing tied head weights. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
