---
type: module
path: "@root/src/Kit/Classical/Prepare/OneHot.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, prepare, one-hot]
aliases: [OneHot, Kit.Classical.Prepare.OneHot]
---

# OneHot

> `@Kit.Classical.Prepare.OneHot`: indicator columns for the values of each input column, fitted on training rows.

## Purpose

Turns a column of category codes into indicator columns, so that a numeric estimator can read them. The fit records the values seen. A value that was not seen is refused, so no new category appears by accident.

## Interface

### Signatures

```pudu
export type OneHot = { categories: Array[Array[Float64]] }

export fn fitOneHot(features: &Tensor) -> Fallible[OneHot]
export fn applyOneHot(encoding: &OneHot, features: &Tensor) -> Fallible[Tensor]
```

### Governance

- `fitOneHot` keeps the distinct values of each input column, sorted ascending.
- `applyOneHot` answers one output column per distinct value of each input column. The order is the input columns first, then the sorted values. The output holds `1.0` where the input equals that value and `0.0` elsewhere.
- A value that the fit did not see is refused with `InvalidArgument`. The message names the column and the value.
- `fitOneHot` refuses a tensor whose rank is not two, or that has no row or no column, with `ShapeMismatch`. `applyOneHot` refuses a width that differs from the fitted width with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (the matrix checks), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Selection/Search]] (through a trainer). A trainer fits the encoder on its training rows only.

## Algorithm

1. `fitOneHot` runs `matrixOf`, then reads each column and keeps its sorted distinct values.
2. `applyOneHot` checks the width. For each input row it writes the indicators of each column in turn, one per fitted value.
3. A value missing from a column's list stops the call with the refusal.

## Negative Logic (Prohibited Paths)

- Do NOT add an unseen value as a new column at apply time. That would change the width the fitted model expects.
- Do NOT map an unseen value to all zeros. An all-zero block would look like a real category that matches no value.

## Edge Cases

- A column with one distinct value gives one indicator, always one.
- Input columns of different distinct counts give output blocks of different sizes. The total width is the sum.

## Depth

DEPTH MODERATE. Two functions over one record. Deletion test: each caller would rebuild the category lists and the unseen-value rule on its own.

## Grill Log

- **Q:** Why is an unseen value refused and not encoded as all zeros?
  **A:** An all-zero block would look like a valid answer that matches no category. The caller would not know the value was new. _Rejected:_ encoding unseen values as all zeros. **RESOLVED**
- **Q:** Why are the categories sorted?
  **A:** A fixed order makes the output columns the same on every call, and the model's weights line up with them. _Rejected:_ the order of first appearance, which depends on row order. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Selection/Search]]
- [[test/Kit/ClassicalTest]]
