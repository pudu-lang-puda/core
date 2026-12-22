---
type: module
path: "@root/src/Kit/Training/Metrics/Residuals.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, metrics, regression, residuals]
aliases: [Residuals, Kit.Training.Metrics.Residuals]
---

# Residuals

> `@Kit.Training.Metrics.Residuals`: regression errors gathered over batches.

## Purpose

Collects regression errors over any number of batches. The state holds sums of squared and absolute errors, and the mean and spread of the targets. The spread of the targets is updated around a running mean, so large targets lose no digits, and two partial results merge into the result over all rows. The merge is the same whether the rows arrive in one batch or in several.

## Interface

### Signatures

```pudu
export type Residuals = { rows: Int, squared: Float64, absolute: Float64, mean: Float64, spread: Float64 }
export const EMPTY: Residuals

export fn observe(seen: &Residuals, predicted: &Array[Float64], actual: &Array[Float64]) -> Fallible[Residuals]
export fn merge(left: &Residuals, right: &Residuals) -> Residuals
export fn meanSquared(seen: &Residuals) -> Float64
export fn rootMeanSquared(seen: &Residuals) -> Float64
export fn meanAbsolute(seen: &Residuals) -> Float64
export fn determination(seen: &Residuals) -> Fallible[Float64]
```

`Residuals` derives `Show`, `Ord`, `Encode`, and `Decode`.

### Governance

- `EMPTY` holds no rows, and its means are zero.
- `observe` takes one prediction per target. Lists of different lengths are refused with `ShapeMismatch`.
- `merge` answers the rows of both. Merging two empty states answers `EMPTY`.
- `meanSquared` is the sum of squared errors over the rows, and `meanAbsolute` the sum of absolute errors over the rows. Both are zero with no rows.
- `rootMeanSquared` is the square root of the mean squared error, in the unit of the target.
- `determination` is one minus the sum of squared errors over the sum of squared distances of the targets from their mean. It is negative when the mean predicts better than the model. It is refused with `InvalidArgument` when the targets do not vary.

- The root-mean-square reads `Elementary.sqrt`, so an undefined residual gives an undefined value.

### Linkage

- **Requires:** [[Float]], [[Option]], [[Error]], [[Json]], [[Order]], [[Show]].
- **Consumed by:** the test [[test/Kit/MetricReferenceTest]].

## Algorithm

1. `observe` checks the lengths, then folds each row into the state as a one-row state. The error of a row is its prediction minus its target.
2. `merge` adds the sums of squared and absolute errors. The new mean is the left mean plus the difference of the means times the right share of rows.
3. The new spread is the left spread plus the right spread plus the squared difference of the means, weighed by the product of the row counts over the total.
4. The means of the errors divide the sums by the row count, with zero for no rows.

## Negative Logic (Prohibited Paths)

- Do NOT divide by zero rows. The means answer zero when there are no rows.
- Do NOT compute the spread from raw sums of squares of the targets. The running mean keeps large targets accurate.
- Do NOT answer a determination for targets that do not vary.

## Edge Cases

- A batch of one row gives its absolute and squared error exactly.
- Merging an empty state with a populated one answers the populated state's rows.
- Targets that are all equal make `determination` refuse.

## Depth

DEPTH MODERATE. The running-mean merge and the four error means are shared by every regression metric in the training package. Deletion test: each batch loop would repeat the mean and spread updates.

## Grill Log

- **Q:** Why keep the spread around a running mean? **A:** The module doc states that large targets then lose no digits, and two partial results merge into the result over all rows. _Rationale:_ the merge formula combines two means and two spreads exactly. **RESOLVED**
- **Q:** What does a negative determination mean? **A:** The model's squared error exceeds the squared error of predicting the mean target, so the mean predicts better. _Rationale:_ the function's comment states that negative values mean the mean predicts better. **RESOLVED**
- **Q:** Why is determination refused for constant targets? **A:** Its denominator is the spread of the targets, which is zero, and the function refuses a spread that is not positive. _Rationale:_ the check `seen.spread > 0.0` is the stated domain. **RESOLVED**

## Referenced by

[[test/Kit/MetricReferenceTest]]
