---
type: subsystem
layer: 1
units: [tensor]
tags: [subsystem, numerical]
aliases: [Layer 1, Tensor Layer]
---

# Numerical primitives

Layer 1. The tensor unit: storage, layout, construction, elementwise and reduction kernels, linear algebra, and joins.

## Tiers

Storage, Layout, Construct, Ops, Compose, lowest first. Storage holds the tensor record and the lane conversion; Layout holds views and strides; Construct builds tensors from values and seeded streams; Ops holds the reference kernels; Compose joins and splits tensors.

## Key pages

- [[src/Ai/Tensor/Storage/Tensor]] is the tensor record and its conversions.
- [[src/Ai/Tensor/Layout/View]] holds views without copying storage.
- [[src/Ai/Tensor/Construct/Create]] builds tensors.
- [[src/Ai/Tensor/Ops/Elementwise]], [[src/Ai/Tensor/Ops/Reduce]], and [[src/Ai/Tensor/Ops/Linalg]] are the kernels.
- [[src/Ai/Tensor/Compose/Join]] concatenates, stacks, splits, pads, and selects.

## Behaviour

Operations on tensors return a `Result` carrying either the new tensor or an `AiError`. Results are stored as binary64 lanes; a narrower dtype is rounded on write, see [[decisions/ADR-0002-binary64-lane-storage]].

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[domain/Tensor]]
- [[subsystems/Execution abstractions]]
