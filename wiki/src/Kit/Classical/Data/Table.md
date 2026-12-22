---
type: module
path: "@root/src/Kit/Classical/Data/Table.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, data, table]
aliases: [Table, Kit.Classical.Data.Table]
---

# Table

> `@Kit.Classical.Data.Table`: a checked table of rows, one feature row per target, and the shared helpers for matrices and argument checks.

## Purpose

Every estimator in the unit reads a `Table` or a checked `Tensor`. The table checks its shape and its values once, at the boundary. Estimators then read rows without checking them again.

## Interface

### Signatures

```pudu
export type Table = { features: Tensor, targets: Array[Float64] }
export type Predictor = fn(Tensor) -> Fallible[Array[Float64]]

export fn table(features: Tensor, targets: Array[Float64]) -> Fallible[Table]
export fn pick(source: &Table, rows: &Array[Int]) -> Fallible[Table]
export fn classesOf(targets: &Array[Float64]) -> Array[Float64]
export fn matrixOf(features: &Tensor) -> Fallible[Array[Array[Float64]]]
export fn rowsOf(features: &Tensor, columns: Int) -> Fallible[Array[Array[Float64]]]
export fn tensorOf(rows: &Array[Array[Float64]]) -> Fallible[Tensor]
export fn notNegative(name: Str, value: Float64) -> Fallible[()]
export fn atLeast(name: Str, value: Int, least: Int) -> Fallible[()]
```

### Governance

- `table` reads the features with `matrixOf`. A tensor whose rank is not two, or that has no row or no column, is refused with `ShapeMismatch`.
- `matrixOf` refuses any feature that is not finite with `InvalidArgument`. The message names the row and the column.
- `table` refuses a number of targets that differs from the number of rows with `ShapeMismatch`.
- `table` refuses any target that is not finite with `InvalidArgument`. The message names the row.
- `pick` keeps the rows at the given indices, in the given order. A row may appear more than once. The features keep the dtype of the source. The source is not changed.
- `pick` refuses an empty list of rows with `InvalidArgument`. An index outside `0` to `rows - 1` is refused with `OutOfBounds`.
- `classesOf` answers the distinct target values in ascending order.
- `rowsOf` checks the features as `matrixOf` does. It then refuses a width that differs from `columns` with `ShapeMismatch`.
- `tensorOf` builds a Float64 matrix from rows. An empty list of rows is refused with `InvalidArgument`.
- `notNegative` refuses a value that is not finite or is below zero with `InvalidArgument`. The message names the setting.
- `atLeast` refuses a value below `least` with `InvalidArgument`. The message names the setting.
- `Predictor` is the answer of every trainer: a function from a feature tensor to one value per row.

### Linkage

- **Requires:** [[src/Kit/Tensor/Storage/Tensor]] (the feature tensor), [[src/Kit/Core/Errors/Error]] (`KitError`, `Fallible`), [[src/Kit/Core/Types/DType]], [[src/Kit/Core/Types/Shape]].
- **Consumed by:** [[src/Kit/Classical/Linear/LeastSquares]], [[src/Kit/Classical/Linear/Logistic]], [[src/Kit/Classical/Prepare/Scaling]], [[src/Kit/Classical/Prepare/OneHot]], [[src/Kit/Classical/Trees/Tree]], [[src/Kit/Classical/Trees/Forest]], [[src/Kit/Classical/Trees/Boosting]], [[src/Kit/Classical/Geometry/Neighbours]], [[src/Kit/Classical/Geometry/Clusters]], [[src/Kit/Classical/Geometry/Components]], [[src/Kit/Classical/Geometry/NaiveBayes]], [[src/Kit/Classical/Selection/Folds]], [[src/Kit/Classical/Selection/Search]].

## Algorithm

1. `table` runs `matrixOf`, which checks the rank and the sizes and then scans every feature. It then checks the target count and scans the targets. The first failing check answers the refusal.
2. `pick` checks the row list. It then copies the chosen feature values and targets into new arrays.
3. `classesOf` sorts the targets and keeps one value of each run of equal values.
4. `rowsOf` runs `matrixOf`, then checks the width.

## Negative Logic (Prohibited Paths)

- Do NOT drop non-finite rows. A missing or infinite value is a refusal, so the caller sees the defect.
- Do NOT accept a table whose targets are shorter or longer than its rows. A silent truncation would pair values with the wrong rows.

## Edge Cases

- A table of one row and one column is accepted.
- `pick` with an empty row list is refused. An estimator never receives an empty table.

## Depth

DEPTH MODERATE. Four functions, each with one rule. Deletion test: every estimator would repeat the shape and finiteness checks, and the checks would drift apart.

## Grill Log

- **Q:** Why is the table checked once at construction and not in each estimator?
  **A:** Each estimator would otherwise repeat the same checks with the same refusals. One boundary keeps the refusals the same across the unit. _Rejected:_ checks inside each estimator. **RESOLVED**
- **Q:** Why may `pick` repeat a row?
  **A:** Bootstrap sampling draws rows with replacement, and a forest needs that. _Rejected:_ refusing repeated indices, which would forbid bootstrap samples. **RESOLVED**
- **Q:** Why are non-finite values refused and not replaced?
  **A:** A replacement value would be a default the caller did not choose. _Rejected:_ filling values with zero or the mean. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Linear/LeastSquares]]
- [[src/Kit/Classical/Linear/Logistic]]
- [[src/Kit/Classical/Trees/Tree]]
- [[src/Kit/Classical/Trees/Forest]]
- [[src/Kit/Classical/Trees/Boosting]]
- [[src/Kit/Classical/Geometry/Neighbours]]
- [[src/Kit/Classical/Geometry/NaiveBayes]]
- [[src/Kit/Classical/Selection/Search]]
- [[test/Kit/ClassicalTest]]
