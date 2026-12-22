---
type: test
path: "@root/test/Kit/OrderingTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, tensor, ordering, nan]
---

# OrderingTest

> `@Test.Kit.OrderingTest`: order statistics place NaN after every number, and reductions, conversions, ranges, and slices never hide it.

## Contract

The suite runs five fact groups, each checked by a `Rules` schema: `order`, `reductions`, `sparse`, `ranges`, and `slices`. Each failing line names the operation and the values that differ. NaN counts as equal to NaN when the expected and actual values are compared.

- **Success, order:** `sort` ascending on `[3, NaN, 1, 2]` gives `[1, 2, 3, NaN]` with positions `[2, 3, 0, 1]`. Descending gives `[NaN, 3, 2, 1]` with positions `[1, 0, 3, 2]`. Ties keep their order, so `[1, 1, 0, 1]` sorted descending has positions `[0, 1, 3, 2]`. `topk` counts NaN as largest in both directions.
- **Success, running extremes:** `cummax` of `[1, NaN, 3]` gives `[1, NaN, NaN]` with positions `[0, 1, 1]`, and `cummin` of `[1, NaN, 0]` gives `[1, NaN, NaN]`. Once NaN is seen it carries forward.
- **Success, reductions:** `argmax` and `argmin` return the first NaN, and the reduction's own `argmax` agrees. `quantile` and `median` of a set holding NaN return NaN. `median` of `[4, 1, 3, 2]` is 2.5. `logsumexp` of `[inf, 1]` is infinity, of `[-inf, -inf]` is minus infinity, and of a row with NaN is NaN.
- **Success, sparse:** CSR, CSC, and COO conversions with tolerance 0 keep a NaN entry, and the dense round trip returns it. The block (BSR) conversion keeps a block that holds NaN.
- **Success, ranges:** `logspace` from exponent 0 to 1 with three points and base 100, and `geomspace` from 1 to 1000 with four points, both into `Int64`, give `[1, 10, 100]` and `[1, 10, 100, 1000]`. The values are rounded, not the exponents.
- **Success, slices:** the gradient of a sum of `sliceAxis` has the input's shape. Bounds `-3, -1` on four elements select positions 1 and 2 and give `[0, 1, 1, 0]`. A stop of 9 clamps to 4 and gives `[0, 0, 1, 1]`.

## Grill Log

- **Q:** Why does a single suite check ordering, reductions, sparse conversion, ranges, and slices together?
  **A:** Each of those places a NaN or a bound in a different path, and a regression in one of them leaves the others passing. One suite keeps the NaN rules for every path in one place. **RESOLVED**
- **Q:** Why compare NaN as equal to NaN in the helper?
  **A:** IEEE equality makes NaN unequal to itself, so a direct comparison would fail every correct NaN result. The helper treats two NaN values at the same position as agreeing. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Order]], [[src/Kit/Tensor/Ops/Analytics]], [[src/Kit/Tensor/Ops/Indexing]], [[src/Kit/Tensor/Ops/Reduce]], [[src/Kit/Tensor/Ops/Stats]], [[src/Kit/Tensor/Construct/Factories]], [[src/Kit/Tensor/Sparse/Csr]], [[src/Kit/Tensor/Sparse/Formats]], [[src/Kit/Tensor/Sparse/SparseOps]], [[src/Kit/Tensor/Sparse/BlockFormats]], [[src/Kit/Autograd/Ops/Structure]], [[src/Kit/Core/Validation/Rules]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Order]]
