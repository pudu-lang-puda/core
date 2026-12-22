---
type: module
path: "@root/src/Kit/Training/Metrics/Classification.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, metrics, classification, confusion, calibration]
aliases: [Classification, Kit.Training.Metrics.Classification]
---

# Classification

> `@Kit.Training.Metrics.Classification`: decisions over any number of classes, gathered in a confusion table that batches add to.

## Purpose

Scores a classifier over any number of classes. The state is one confusion table, whose cell at true class `t` and predicted class `p` counts the rows with those values. Metrics over many batches therefore equal the metrics over all rows at once, and two tables from separate replicas merge by adding their counts. The module also scores probability outputs: top-k accuracy, log loss, and a binned calibration error.

## Interface

### Signatures

```pudu
export type Confusion = { classes: Int, counts: Array[Int] }
export type ClassScore = { precision: Float64, recall: Float64, f1: Float64, support: Int }
export type Average = | Macro | Weighted | Micro

export fn empty(classes: Int) -> Fallible[Confusion]
export fn observe(table: &Confusion, predicted: &Array[Int], actual: &Array[Int]) -> Fallible[Confusion]
export fn merge(left: &Confusion, right: &Confusion) -> Fallible[Confusion]
export fn perClass(table: &Confusion) -> Array[ClassScore]
export fn summarize(table: &Confusion, average: Average) -> Fallible[ClassificationMetrics]
export fn balancedAccuracy(table: &Confusion) -> Fallible[Float64]
export fn correlation(table: &Confusion) -> Fallible[Float64]
export fn topAccuracy(scores: &Tensor, actual: &Array[Int], count: Int) -> Fallible[Float64]
export fn logLoss(chances: &Tensor, actual: &Array[Int]) -> Fallible[Float64]
export fn calibrationError(chances: &Tensor, actual: &Array[Int], bins: Int) -> Fallible[Float64]
```

`Confusion`, `ClassScore`, and `Average` derive `Show`, `Ord`, `Encode`, and `Decode` where declared. `ClassificationMetrics` is the record of [[Eval]].

### Governance

- `empty` needs at least one class. A smaller count is refused with `InvalidArgument`.
- `observe` takes one predicted and one true class per row. The two lists must have the same length, or the call is refused with `ShapeMismatch`. A class outside `0..classes` is refused with `OutOfBounds`.
- `merge` needs two tables with the same class count. Otherwise it is refused with `ShapeMismatch`.
- `perClass` gives, for each class, precision as hits over predicted-as-class, recall as hits over support, F1 as twice the hits over the sum of predicted and support, and support as the row count of the class. A ratio with a zero denominator is zero.
- `summarize` gives accuracy as correct rows over all rows, and precision, recall, and F1 by the chosen average. `Macro` takes the plain mean over classes. `Weighted` takes the mean weighted by support. `Micro` gives the accuracy for all three. A table with no decisions is refused with `InvalidArgument`.
- `balancedAccuracy` is the mean recall over the classes with support above zero.
- `correlation` is the multi-class correlation between predictions and true classes, in `[-1, 1]`. It is zero when either side never varies.
- `topAccuracy` takes scores `[rows, classes]` and a true class per row. A row is a hit when fewer than `count` classes rank ahead of its true class. Equal scores rank the lower class first. A `count` outside `1..classes` is refused with `InvalidArgument`.
- `logLoss` is the mean negative logarithm of the chance of the true class. A chance of zero answers infinity. Chances must lie in `[0, 1]`.
- `calibrationError` assigns each row's top chance to one of `bins` equal ranges, where each range holds its upper end. It sums, over the ranges, the absolute value of the summed gap between confidence and correctness, and divides by the row count. A bin count below one is refused with `InvalidArgument`.
- Scores that contain NaN are refused with `InvalidArgument`. A true class outside the classes is refused with `OutOfBounds`.

### Linkage

- **Requires:** [[Error]], [[Float]], [[Option]], [[Json]], [[Order]], [[Show]], [[Tensor]], [[Eval]] (`ClassificationMetrics`).
- **Consumed by:** [[Eval]] (imports the record), and the test [[test/Kit/MetricReferenceTest]].

## Algorithm

1. `observe` validates the lengths and the class range of every row, then adds one to the cell of each row's true class and predicted class.
2. `scoreOf` reads the diagonal hit count, the predicted-as count (column sum), and the support (row sum) for a class.
3. `summarize` checks that the table has decisions, selects the averager from the const table `AVERAGERS` keyed by `Average`, and computes the accuracy from the diagonal.
4. `correlation` sums the joint, prediction, and truth products over the classes, then uses the standard multi-class form with the row count.
5. `topAccuracy` counts, for each row, the classes that rank ahead of the true class, using the score and then the class index as the tie rule.
6. `calibrationError` finds the top class of each row, takes its confidence, places it in a bin, and sums the gaps per bin.

## Negative Logic (Prohibited Paths)

- Do NOT average per-batch metrics. Add the tables and score the sum.
- Do NOT divide by zero. A ratio with a zero denominator is zero, and an empty table is refused.
- Do NOT accept a score that is NaN, or a chance outside `[0, 1]`.
- Do NOT accept a true class outside the classes.

## Edge Cases

- A class that is never predicted has precision zero. A class that never occurs has recall zero.
- With one class present in the truth, `balancedAccuracy` averages only that class.
- A confidence of exactly zero falls in the first bin, and a confidence of one falls in the last.
- A log loss over a chance of zero for the true class answers infinity.

## Depth

DEPTH DEEP. The confusion table, the averagers, the correlation, the ranking helper, the log loss, and the calibration bins live here. Deletion test: each metric would rebuild its own count of hits, predictions, and supports from the rows.

## Grill Log

- **Q:** Why keep a confusion table as the only state? **A:** Every metric is a function of the counts, so a table that batches add to gives the same metric as all rows at once. _Rationale:_ the module doc states that the table is the only state, and `merge` adds two tables. **RESOLVED**
- **Q:** What does a class that was never predicted score? **A:** Precision zero. `ratio` returns zero when the denominator is zero. _Rationale:_ the module doc states this rule for precision and recall. **RESOLVED**
- **Q:** How are equal scores ranked in `topAccuracy`? **A:** The lower class index ranks first. _Rationale:_ the function's comment states that rule, and the tie is resolved by a comparison on the class index. **RESOLVED**

## Referenced by

[[Eval]] · [[test/Kit/MetricReferenceTest]]
