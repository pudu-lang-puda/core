---
type: module
unit: compute-metal
tier: Backend
module: Kit.Metal.Backend.Session
tags: [module, metal, session, residency]
---

# Kit.Metal.Backend.Session

Managed model-weight residency session owning an isolated `MetalContext`, resident `DeviceBuffer` handles, and a `ResidencyLedger`.

## Contract

- `ModelSession`: binds a `modelId`, isolated `MetalContext`, named `DeviceBuffer` map, `ResidencyLedger`, and precision flag (`fp16`).
- `loadStore(modelId, store, budgetBytes, fp16)`: uploads all 1D/2D model weights once into device memory, enforcing the byte budget.
- `matmulWeight(session, name, input, transposeB)`: executes `input @ residentWeight` on GPU without re-uploading weights.
- `unload(session)`: releases every resident weight buffer and destroys the underlying `MetalContext`.

## Grill Log

- **Q:** How does `ModelSession` prevent leaked GPU memory across model reloads?
  **A:** Resolved — `unload` explicitly releases every tracked `DeviceBuffer`, updates `ResidencyLedger`, and destroys the owning `MetalContext`.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Context]]
- [[src/Kit/Compute/Memory/Residency]]
