---
type: module
unit: compute-metal
tier: Backend
module: Kit.Metal.Backend.Session
tags: [module, metal, session, residency]
---

# Kit.Metal.Backend.Session

Managed model-weight residency session owning an isolated `MetalContext` and resident `DeviceBuffer` handles by name.

## Contract

- Exports: `ModelSession`, `create`, `uploadWeight`, `releaseWeight`, `matmulWeight`, `unload`, `residentBytes`. There is no `loadStore`.
- `ModelSession`: binds a `modelId`, isolated `MetalContext`, named `DeviceBuffer` map, and precision flag (`fp16`).
- `uploadWeight` refuses a name the session already holds.
- `releaseWeight(session, name)` frees one weight and refuses an unknown name.
- `matmulWeight(session, name, input, transposeB)` executes `input @ residentWeight` on the device without re-uploading the weight. It checks widths before it uploads anything, and it releases its temporary buffers on every path.
- `unload(session)` releases all weights and reports the first failure.

## Grill Log

- **Q:** Why is a second upload of the same name refused instead of replacing the buffer?
  **A:** An earlier session value would still name the freed buffer. Releasing a weight is explicit, so the caller decides when a name is free again. _Rejected:_ silent replacement. **RESOLVED**

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Context]]
- [[src/Kit/Compute/Memory/Residency]]
