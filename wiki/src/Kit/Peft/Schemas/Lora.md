---
type: module
path: "@root/src/Kit/Peft/Schemas/Lora.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, schemas]
---

# Lora (Schemas)

> `@Kit.Peft.Schemas.Lora`: dedicated validation schema for `LoraConfig`.

## Grill Log
- **Q:** What invariants guard `LoraConfig`?
  **A:** `rank >= 1`, finite positive `alpha`, and non-empty `targetSuffixes`. _Rationale:_ prevents degenerate zero-rank adapters. _Rejected:_ unchecked configs. **RESOLVED**

## Referenced by
[[src/Kit/Peft/Adapters/Lora]]
