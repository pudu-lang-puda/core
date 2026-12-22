---
type: module
path: "@root/src/Kit/Tensor/Ops/Order.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, ordering, nan]
aliases: [Order, Total Order]
---

# Order

> `@Kit.Tensor.Ops.Order`: one total order over floating values, with NaN placed after every number.

## Purpose

Defines the single ordering that the order statistics of the tensor unit share. A number is before another value when the other value is NaN or a larger number. NaN is never before anything. Positions are ranked with a stable merge sort, so tied values keep their original order.

## Interface

### Signatures

```pudu
export fn before(a: Float64, b: Float64) -> Bool
export fn ranked(values: &Array[Float64], descending: Bool) -> Array[Int]
```

### Governance

- `before(a, b)` is true when `a` is a number and `b` is NaN, or when both are numbers and `a < b`. Two NaN values are not before each other.
- `ranked` returns the positions of `values` in order. Ascending order puts NaN last. Descending order puts NaN first, then the numbers from largest to smallest.
- Ties keep their original order in both directions.
- Infinities are ordinary numbers and sort by value.

### Linkage

- **Requires:** `Std.Math.Float`.
- **Consumed by:** [[src/Kit/Tensor/Ops/Analytics]] (`sort`, `argsort`), [[src/Kit/Tensor/Ops/Indexing]] (`topk`), [[src/Kit/Tensor/Ops/Stats]] (`quantile`, `median`).

## Algorithm

- `ranked` is a bottom-up stable merge sort over an array of positions, comparing the values they name through `before`. It runs in O(n log n) comparisons.
- Descending order uses the reversed comparison `before(b, a)`. This places NaN first and, because the merge takes the left run on ties, keeps tied positions in place.

## Negative Logic (Prohibited Paths)

- Do not compare floats with a raw `<` inside an order statistic. Every caller goes through `before`, so NaN lands in the same place everywhere.
- Do not sort NaN as zero, and do not drop it from the ranking.
- Do not use an unstable sort. Tied positions must keep their order, because callers read indices back.

## Depth

DEPTH MODERATE. One comparison and one sort replace three ad hoc NaN rules. Deletion test: each order statistic would reimplement NaN placement and leave arrays unsorted around a NaN.

## Grill Log

- **Q:** Why one module for the order instead of a NaN rule in each caller?
  **A:** Three separate sorts treated NaN in three ways, and some left arrays unsorted around a NaN. One definition lets `sort`, `topk`, and `quantile` agree on where NaN falls, and it can be tested once. _Rejected:_ a NaN check inside each caller, which drifts. **RESOLVED**
- **Q:** Why a stable merge sort and not a faster unstable sort?
  **A:** Tied positions are returned as indices, so their order is part of the result. A stable merge sort keeps that order at O(n log n) without a secondary tie-break key. _Rejected:_ an unstable sort with a position tie-break, which adds code for the same guarantee. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/Ops/Analytics]] · [[src/Kit/Tensor/Ops/Indexing]] · [[src/Kit/Tensor/Ops/Stats]] · [[test/Kit/OrderingTest]]
