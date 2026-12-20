---
type: module
path: "@root/src/Kit/Interop/Bundle/Loader.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, bundle]
---

# Loader (Bundle)

> `@Kit.Interop.Bundle.Loader`: safe model bundle manifest verification with schema enforcement and checksum comparison.

## Grill Log
- **Q:** What error kind is returned on checksum mismatch?
  **A:** `Error.IntegrityFailure`. _Rationale:_ distinguishes tampering/corruption from invalid arguments. _Rejected:_ generic `InvalidArgument`. **RESOLVED**

## Referenced by
[[test/Kit/InteropAppsTest]]
