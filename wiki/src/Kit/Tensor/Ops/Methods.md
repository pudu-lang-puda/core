---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Methods.pudu
---

# `Kit.Tensor.Ops.Methods`

Tensor method-parity helpers: `newZeros`, `newOnes`, `newFull`, `newTensor`, `reshapeAs`, `viewAs`, `typeAs`, `elementSize`, `nbytes`, `ndim`, `isFloatingPoint`, `isSameSize`, `isNonzero`, `promoteTypes`, `tolist`, `diagonal`, `movedim`, `swapdims`, `msort`, `prod`, `any`, `arccosh`, `arcsinh`, `arctanh`, `fix`, and broadcast-reducing `sumToSize`.

## Grill Log

- **Q**: How does `sumToSize` reduce arbitrary broadcast axes in one pass?
  **A**: Maps each source flat coordinate directly to its target flat offset (collapsing leading padded axes and size-1 target axes) in a single $O(N)$ pass.
- **Q**: Why does `msort` sort along the first axis?
  **A**: `msort` sorts each column of a rank-2 tensor, so the first axis is the one that comes out in order. Sorting along the last axis would order each row instead. _Rationale:_ every column of the result is in order. _Rejected:_ the last axis, which `sort` uses by default. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
