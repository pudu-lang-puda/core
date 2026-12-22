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
- **Q:** Why does `GgufTensorType` also name F64, BF16, I8, I16, I32, and I64?
  **A:** Archive directories record these element types, and the archive reader must name each one to refuse or decode it. Their encodings are kept in [[src/Kit/Interop/Gguf/Blocks]], their metadata values in [[src/Kit/Interop/Gguf/Value]], and whole archives in [[src/Kit/Interop/Gguf/Archive]]. _Rationale:_ a type that is named but not decodable is refused by name, never misread. _Rejected:_ leaving these types unnamed, which would make a valid directory unreadable. **RESOLVED**

## Referenced by
- [[test/Kit/InteropAppsTest]]
- [[src/Kit/Interop/Gguf/Archive]]
