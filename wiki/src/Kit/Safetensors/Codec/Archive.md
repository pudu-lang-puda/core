---
type: module
path: "@root/src/Kit/Safetensors/Codec/Archive.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, safetensors, codec]
---

# Archive

> `@Kit.Safetensors.Codec.Archive`: Safetensors archive writer (8-byte space-padded JSON header) and validated reader.

## Grill Log
- **Q:** Should `writeArchive` pad the JSON header to an 8-byte boundary with ASCII spaces?
  **A:** Yes, matching the Safetensors alignment convention so tensor data begins 8-byte aligned. _Rationale:_ direct compatibility with standard readers. _Rejected:_ unaligned headers. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
