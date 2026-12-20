---
type: domain
tags: [domain]
aliases: [Devices]
---

# Device

- **Definition:** The place a tensor's storage lives: a device family and an ordinal within that family.
- **Canonical name:** Device. The host processor is the CPU device with ordinal 0.
- **Not:** Backend. A device is where data lives; a backend is what computes on it. One device may be served by more than one backend, and dispatch chooses between them.
- **Families:** A closed set of device kinds, each with a display name and a flag for unified memory, held in a `const` table.
- **Implemented in:** [[src/Kit/Core/Platform/Device]]. The CPU backend serves the CPU device; see [[seams/Backend]].

## Referenced by

- [[domain/_MOC]]
- [[domain/Tensor]]
- [[seams/Backend]]
