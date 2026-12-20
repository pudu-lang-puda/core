---
type: module
path: "@root/src/Kit/Safetensors/Format/Header.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, security]
---

# Header

> `@Kit.Safetensors.Format.Header`: bounded Safetensors header types, sharded index metadata, and strict no-gap/no-overlap tiling validator.

## Grill Log
- **Q:** What is the header byte cap?
  **A:** `MAX_HEADER_BYTES = 100_000_000` (100 MB), rejecting oversized headers before allocation. _Rationale:_ prevents DoS OOM on untrusted artifacts. _Rejected:_ unbounded header size. **RESOLVED**

## Referenced by
[[src/Kit/Safetensors/Schemas/Header]] · [[src/Kit/Safetensors/Codec/Archive]]
