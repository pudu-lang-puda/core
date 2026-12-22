---
type: module
path: "@root/src/Kit/Classical/Geometry/Neighbours.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, geometry, neighbours, knn]
aliases: [Neighbours, Kit.Classical.Geometry.Neighbours]
---

# Neighbours

> `@Kit.Classical.Geometry.Neighbours`: k-nearest-neighbour prediction by Euclidean distance.

## Purpose

Predicts a row from the rows nearest to it. No model is fitted. The training table is kept and searched at each query.

## Interface

### Signatures

```pudu
export fn predictNeighbours(table: &Table, goal: Goal, count: Int, features: &Tensor) -> Fallible[Array[Float64]]
export fn squaredDistance(left: &Array[Float64], right: &Array[Float64]) -> Float64
```

### Governance

- Distance is Euclidean over all feature columns. `squaredDistance` answers the sum of squared differences, without the root.
- `count` must be at least one and at most the number of training rows. Any other value is refused with `InvalidArgument`.
- Rows are ordered by squared distance. Equal distances keep the earlier row first. The first `count` rows are the neighbours.
- For `Regression`, the answer is the mean of the neighbours' targets.
- For `Classification`, the answer is the class with the largest share of the neighbours. The shares are the mean of each class indicator. Equal shares go to the lowest class. This is `decided` in [[src/Kit/Classical/Trees/Tree]].
- A query width that differs from the table width is refused with `ShapeMismatch`. Query features that are not finite are refused with `InvalidArgument`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]], [[src/Kit/Classical/Trees/Tree]] (the `Goal` type, `outcomesOf`, `decided`), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Geometry/Clusters]] (`squaredDistance`), [[test/Kit/ClassicalTest]].

## Algorithm

1. Check the count, then the query width.
2. Compute the squared distance from the query to every row.
3. Sort the row indices by distance. Two rows at the same distance keep row order, so the sort is fixed by the index.
4. Take the first `count` rows. Average their outcomes. For classification, the outcomes are the class indicators, so the average is the class shares. `decided` picks the answer.

## Negative Logic (Prohibited Paths)

- Do NOT use the square root for the ordering. Squared distance orders the same way and is exact.
- Do NOT break distance ties at random. A fixed rule keeps the answer repeatable.

## Edge Cases

- `count` equal to the row count averages or votes over the whole table.
- A query equal to a training row still uses the same rule. The row is not excluded.

## Depth

DEPTH MODERATE. Two public functions with one search rule. Deletion test: the tie rule and the vote rule would be reimplemented by any caller that needs neighbours.

## Grill Log

- **Q:** Why is the earlier row kept on equal distances?
  **A:** The training table has a fixed order, so the answer is the same on every call. _Rejected:_ random breaks. **RESOLVED**
- **Q:** Why is squared distance used for the search?
  **A:** Squared distance has the same order as distance. The square root adds cost and no information. _Rejected:_ the root. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[test/Kit/ClassicalTest]]
