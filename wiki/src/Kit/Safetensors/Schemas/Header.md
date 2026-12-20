---
type: module
path: "@root/src/Kit/Safetensors/Schemas/Header.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, schemas]
---

# Header (Schemas)

> `@Kit.Safetensors.Schemas.Header`: dedicated validation schema for `HeaderMeta`.

## Grill Log
- **Q:** What rules guard `HeaderMeta`?
  **A:** Non-negative bounded `dataBytes`, valid interchange dtype strings, and unique non-empty tensor names. _Rationale:_ enforces security boundary before payload reads. _Rejected:_ inline checks inside codec. **RESOLVED**

## Referenced by
[[src/Kit/Safetensors/Codec/Archive]]
