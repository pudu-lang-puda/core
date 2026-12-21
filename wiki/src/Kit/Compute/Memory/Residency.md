---
type: module
unit: compute
tier: Memory
module: Kit.Compute.Memory.Residency
tags: [module, compute, memory, residency]
---

# Kit.Compute.Memory.Residency

Hardware-independent device-resident buffer accounting and budget enforcement.

## Contract

- `StorageLocation`: `HostLanes | DeviceResident | SharedUnified`.
- `DeviceTensorRef`: tracks opaque handle, context ID, device, storage location, dtype, shape, logical bytes, and physical device bytes.
- `ResidencyLedger`: enforces a strict byte budget across resident model weights and device intermediates, tracking active bytes, peak bytes, uploads, and releases.

## Grill Log

- **Q:** Why keep `ResidencyLedger` in Layer 2 (`Kit.Compute`) instead of Layer 3 (`Kit.Metal`)?
  **A:** Resolved — Keeping residency accounting hardware-independent in Layer 2 lets future backends (e.g., CUDA or Vulkan) share the same budget and ownership model without coupling to Metal.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Context]]
