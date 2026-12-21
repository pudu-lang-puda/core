---
type: module
unit: tensor
tier: Layout
source: src/Kit/Tensor/Layout/Transform.pudu
---

# `Kit.Tensor.Layout.Transform`

Structural tensor transformations built on top of `Kit.Tensor.Layout.View`: range flattening, unflattening, axis movement and swapping, narrowing, chunking, unbinding, axis flips, 90-degree rotations, circular rolls, and per-axis tiling.

## Exports

- `flattenRange`, `unflatten`, `moveaxis`, `swapaxes`
- `narrow`, `chunk`, `unbind`
- `flip`, `fliplr`, `flipud`, `rot90`, `roll`, `repeat`

## Grill Log

- **Q**: Why `flattenRange` instead of overloading `View.flatten`?
  **A**: Preserves `View.flatten(tensor)` as a 1-arg zero-ceremony helper while exposing `[startDim .. endDim]` flattening in `Transform`.
- **Q**: How does `roll` handle negative shifts larger than the axis extent?
  **A**: Normalizes via `((shift % extent) + extent) % extent` before modular coordinate lookup.

## Referenced by

- [[src/Kit/Tensor/README]]
