---
type: module
path: "@root/src/Kit/Interop/Gguf/Format.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, gguf]
---

# Format (GGUF)

> `@Kit.Interop.Gguf.Format`: bounded GGUF v2/v3 binary header inspector and 32-weight Q4_0 block dequantizer.

## Grill Log
- **Q:** What version numbers are accepted by `inspectHeader`?
  **A:** Versions 2 and 3 with exact `GGUF` magic (`[71, 71, 85, 70]`) and non-negative tensor/KV counts. _Rationale:_ rejects corrupt or unsupported binary headers safely. _Rejected:_ accepting arbitrary versions. **RESOLVED**

## Referenced by
[[test/Kit/InteropAppsTest]]
