---
type: domain
tags: [domain]
aliases: [Tensor, Tensors]
---

# Tensor

- **Definition:** A strided, typed view over packed storage. It holds its lanes, its element type, its shape, its strides, an offset, and the device it lives on.
- **Canonical name:** Tensor. Storage is always spelled that way in code and text.
- **Not:** Array. An `Array` is the language collection; a tensor adds a dtype, a device, and a stride layout.
- **Implemented in:** [[src/Kit/Tensor/Storage/Tensor]]. Views and reshapes are in [[src/Kit/Tensor/Layout/View]].
- **Constructed by:** [[src/Kit/Tensor/Construct/Create]], for example zeros, ones, full, arange, eye, and seeded uniform or normal draws.
- **Storage rule:** Elements are stored as binary64 lanes. A narrower dtype is rounded on write. See [[decisions/ADR-0002-binary64-lane-storage]].

## Referenced by

- [[domain/_MOC]]
- [[domain/DType]]
- [[domain/Shape]]
- [[domain/Device]]
- [[seams/Backend]]
