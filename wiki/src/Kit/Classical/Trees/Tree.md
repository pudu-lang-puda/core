---
type: module
path: "@root/src/Kit/Classical/Trees/Tree.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, trees, cart]
aliases: [Tree, Kit.Classical.Trees.Tree]
---

# Tree

> `@Kit.Classical.Trees.Tree`: a binary regression or classification tree, grown by the split that lowers the summed squared error most.

## Purpose

A tree answers one value per row for regression, or one class for classification. Classification uses the same split rule as regression. Each class becomes one column of zeros and ones, so the Gini rule and the squared error are one rule.

## Interface

### Signatures

```pudu
export type Goal = Regression | Classification
export type TreeSettings = { depth: Int, leaf: Int, columns: Option[Int] }
export type Node = { column: Int, threshold: Float64, left: Int, right: Int, answer: Array[Float64] }
export type Tree = { nodes: Array[Node], classes: Array[Float64], columns: Int }
export type Outcomes = { values: Array[Float64], width: Int, classes: Array[Float64] }

export fn fitTree(stream: &Stream, table: &Table, goal: Goal, settings: &TreeSettings) -> Threaded[Stream, Tree]
export fn predictTree(tree: &Tree, features: &Tensor) -> Fallible[Array[Float64]]
export fn outcomesOf(goal: Goal, targets: &Array[Float64]) -> Fallible[Outcomes]
export fn decided(answer: &Array[Float64], classes: &Array[Float64]) -> Float64
export fn leafOf(tree: &Tree, row: &Array[Float64]) -> Int
export fn checkTree(settings: &TreeSettings, columns: Int) -> Fallible[()]
export fn grown(stream: &Stream, rows: &Array[Array[Float64]], outcomes: &Outcomes, chosen: Array[Int], settings: &TreeSettings) -> Threaded[Stream, Tree]
```

`Node` is a leaf when `column` is negative. Otherwise it is a split on `column`. Its `left` and `right` are indices into `nodes`. The root is node zero.

### Governance

- A split sends every value up to its threshold to the left child. Values above it go right.
- A threshold lies halfway between two neighbouring distinct values of the column. When rounding leaves no value strictly between them, the threshold is the lower value.
- For classification, each class is one output column holding `1.0` for rows of that class and `0.0` otherwise. The leaf output is the fraction of each class. The classes are the distinct targets in ascending order.
- For regression, the output is the target itself. A split is chosen by the drop in summed squared error about the node means. For class columns this is the Gini rule.
- A split must leave at least `leaf` rows on each side, and its two values must differ. Ties take the first column and the lowest threshold.
- `depth` is the largest number of splits on any path. Zero gives a single leaf. A node splits only when its depth is below `depth` and it holds at least `2 * leaf` rows.
- `columns` of `Some(k)` tries `k` distinct random columns at each node, drawn from the stream. `None` tries every column.
- `checkTree` refuses a `depth` below zero, a `leaf` below one, or a `columns` value below one or above the width, with `InvalidArgument`.
- `fitTree` reads the stream and answers the advanced stream with the tree, as `Threaded[Stream, Tree]`. The stream is advanced only when the settings draw columns.
- `predictTree` answers the leaf mean for regression. For classification it answers the class with the largest fraction. Equal fractions take the lowest class. This is `decided`.
- `leafOf` answers the index of the leaf that a row reaches.
- `predictTree` refuses a feature width that differs from the fitted width with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]], [[src/Kit/Random/Sources/Stream]] (column sampling), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Trees/Forest]], [[src/Kit/Classical/Trees/Boosting]], [[src/Kit/Classical/Geometry/Neighbours]] (the `Goal` type and `decided`), [[src/Kit/Classical/Geometry/NaiveBayes]] (`decided`).

## Algorithm

1. `outcomesOf` builds the targets as columns: the raw targets for regression, or the class indicator columns for classification.
2. The root holds every chosen row. Pending nodes wait on a stack, and the left child is taken before the right.
3. For each pending node, its answer is the mean of each outcome column over its rows.
4. If the node may split, draw its columns. For each column, sort the rows by that value. Test each threshold between neighbouring distinct values that leaves both sides at or above `leaf` rows.
5. For each candidate, compute the gain: the squared sum of the centred outcomes on each side, divided by that side's row count. Keep the candidate with the largest gain. A later candidate must beat the best by a small margin, so rounding never decides between equals.
6. If no split is kept, the node stays a leaf. Otherwise its two children join the stack.

## Negative Logic (Prohibited Paths)

- Do NOT use a second impurity for classes. A separate Gini calculation would need its own tie rule and would drift from the regression rule.
- Do NOT place the threshold on a value. Halfway points keep training values from sitting on a boundary.

## Edge Cases

- A node whose rows all share one value makes a leaf.
- A `leaf` above half the row count leaves no split with two qualifying children, so the tree is one leaf.

## Depth

DEPTH DEEP. Each split is one rule. Forests and boosting both build on this one fit, so it is the only place the split rule lives. Deletion test: the forest and boosting would each rebuild splitting and its tie rules.

## Grill Log

- **Q:** Why is classification one column per class?
  **A:** The squared error over the indicator columns equals the Gini impurity up to a factor. One rule then serves both goals. _Rejected:_ a separate Gini split. **RESOLVED**
- **Q:** Why is the threshold halfway between values?
  **A:** A threshold on a training value would classify that value on its edge. The midpoint keeps each side clear. _Rejected:_ thresholds equal to the lower value. **RESOLVED**
- **Q:** Why do ties take the first column and the lowest threshold?
  **A:** A fixed order makes the same data give the same tree on every run. _Rejected:_ random tie breaks, which would make ties depend on the stream. **RESOLVED**
- **Q:** Why is `leaf` a minimum row count?
  **A:** A leaf with one row fits noise. The minimum gives the caller direct control over that. _Rejected:_ a minimum on the error gain, which is harder to choose. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Trees/Forest]]
- [[src/Kit/Classical/Trees/Boosting]]
- [[src/Kit/Classical/Geometry/Neighbours]]
- [[test/Kit/ClassicalTest]]
