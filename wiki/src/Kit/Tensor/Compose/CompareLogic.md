---
type: module
unit: tensor
tier: Compose
source: src/Kit/Tensor/Compose/CompareLogic.pudu
---

# `Kit.Tensor.Compose.CompareLogic`

Direct comparison, boolean logic, global extrema, joining aliases, finite-difference gradients, N-dimensional histograms, static-shape nonzero indexing, strided scatter, deterministic 64-bit FNV-1a content hashing, and general $L_p$ norms.

## Exports

- Comparisons & logic: `equal`, `greater`, `greaterEqual`, `less`, `lessEqual`, `notEqual`, `logicalAnd`, `logicalOr`, `logicalXor`, `selectWhere`
- Reductions & joining: `max`, `min`, `cat`, `concatenate`
- Analysis & layout helpers: `gradient`, `histogramdd`, `nonzeroStatic`, `asStridedScatter`, `hashTensor`, `nativeNorm`

## Grill Log

- **Q**: Why is conditional selection exported as `selectWhere` instead of `where`?
  **A**: `where` is a reserved keyword in Pudu 0.1.5 and cannot be used as an identifier; `selectWhere` delegates directly to `Elementwise.choose`. **Status:** RESOLVED

- **Q**: How does `gradient` handle boundary elements along each axis?
  **A**: Interior points use second-order central differences $(f_{i+1} - f_{i-1}) / (2h)$, while first and last boundary points use first-order forward and backward differences with spacing $h > 0$. **Status:** RESOLVED

- **Q**: What does `hashTensor` return and what inputs does it mix?
  **A**: Returns a deterministic `UInt64` FNV-1a hash over the tensor's logical dtype byte width, rank, shape extents, and canonicalized IEEE 754 bit patterns of every element in row-major view order. **Status:** RESOLVED

- **Q**: How does `asStridedScatter` validate write positions?
  **A**: Computes target storage offsets via `Tensors.positionsOf(size, stride, storageOffset)`, checks every offset against the dense target buffer length, and writes `src` values into a fresh copy so the input tensor remains immutable. **Status:** RESOLVED

## Referenced by

- [[src/Kit/Tensor/README]]
