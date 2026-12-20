---
type: domain
tags: [domain]
aliases: [Shapes, Extents]
---

# Shape

- **Definition:** The ordered list of extents of a tensor. Its rank is the number of extents.
- **Canonical name:** Shape. Strides are named strides; they are never called shape.
- **Not:** Dimensions, size. The count of elements is the element count, a derived value.
- **Bounds:** A shape is validated against the element limit and the rank limit in [[src/Kit/Core/Constants/Limits]] before any storage is allocated.
- **Broadcasting:** Two shapes broadcast from their trailing extents; a mismatch is refused with a shape-mismatch error.
- **Strides:** Row-major strides are derived from a shape. A layout is contiguous when its strides equal the row-major strides.
- **Implemented in:** [[src/Kit/Core/Types/Shape]].

## Referenced by

- [[domain/_MOC]]
- [[domain/Tensor]]
- [[domain/DType]]
