---
type: module
path: "@root/src/Kit/Interop/Schemas/Bundle.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, schemas, security]
---

# Bundle (Schemas)

> `@Kit.Interop.Schemas.Bundle`: `BundleManifest` and dedicated security validation schema blocking path traversal.

## Grill Log
- **Q:** Why must `weightFiles` reject `..` and leading `/`?
  **A:** Model manifests are untrusted inputs; relative path traversal could read arbitrary host files. _Rationale:_ strict security boundary. _Rejected:_ trusting manifest paths. **RESOLVED**

## Referenced by
[[src/Kit/Interop/Bundle/Loader]]
