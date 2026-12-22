---
type: module
path: "@root/src/Kit/Training/Metrics/Ranking.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, metrics, ranking, roc, precision-recall]
aliases: [Ranking, Kit.Training.Metrics.Ranking]
---

# Ranking

> `@Kit.Training.Metrics.Ranking`: how well scores put relevant rows ahead of the others.

## Purpose

Scores a ranking by the area under the ROC curve and by average precision. Both are computed from the thresholds of the scores. A threshold admits every row whose score is at least that value, so rows that share one score enter together, and the order of tied rows never changes an answer.

## Interface

### Signatures

```pudu
export type Threshold = { score: Float64, relevant: Int, other: Int }

export fn thresholds(scores: &Array[Float64], relevant: &Array[Bool]) -> Fallible[Array[Threshold]]
export fn rocArea(scores: &Array[Float64], relevant: &Array[Bool]) -> Fallible[Float64]
export fn averagePrecision(scores: &Array[Float64], relevant: &Array[Bool]) -> Fallible[Float64]
```

`Threshold` derives `Show`, `Ord`, `Encode`, and `Decode`.

### Governance

- `thresholds` takes one label per score. An empty list, or lists of different lengths, are refused with `ShapeMismatch`. A NaN score is refused with `InvalidArgument`.
- `thresholds` answers one entry for each distinct score, from the highest down. Each entry holds the count of relevant rows and of other rows that score at least that value. The last entry admits every row.
- `rocArea` is the chance that a relevant row outscores another row, with ties counted as half. It refuses a ranking without relevant rows or without other rows, with `InvalidArgument`.
- `averagePrecision` is the sum, over the thresholds, of the precision at each threshold weighed by the relevant rows that threshold adds, divided by the number of relevant rows. Nothing is interpolated. A ranking without relevant rows is refused with `InvalidArgument`.

### Linkage

- **Requires:** [[Float]], [[Error]], [[Json]], [[Order]], [[Show]].
- **Consumed by:** the test [[test/Kit/MetricReferenceTest]].

## Algorithm

1. `thresholds` pairs each score with its label, sorts the rows by descending score, and walks them.
2. The running counts of relevant and other rows are updated. An entry is written at the last row of each group of equal scores.
3. `rocArea` walks the entries. For each one it adds the new other rows times the sum of the relevant rows so far before and including the step, then divides by twice the product of the two totals. This is the trapezoid area with ties counted as half.
4. `averagePrecision` walks the entries. For each one it adds the new relevant rows times the precision at the threshold, then divides by the total relevant rows.

## Negative Logic (Prohibited Paths)

- Do NOT answer a ranking with NaN scores. Refuse them.
- Do NOT interpolate the precision curve. Each threshold is taken as it is.
- Do NOT divide by a zero count. A ranking without both kinds of row is refused for the area, and one without relevant rows is refused for average precision.

## Edge Cases

- Every score equal gives one threshold that admits all rows, so the area is one half.
- A ranking whose scores are all distinct has one threshold per row.

## Depth

DEPTH MODERATE. The threshold table is shared by both metrics. Deletion test: each metric would sort the rows and build its own tie groups.

## Grill Log

- **Q:** Why do rows with one score share a threshold? **A:** `thresholds` writes an entry only when the next row has a different score, so tied rows enter together. _Rationale:_ the module doc states that the order of tied rows never changes an answer. **RESOLVED**
- **Q:** How are ties counted in the area under the curve? **A:** As half. The trapezoid form uses the relevant rows before and after each step. _Rationale:_ the function's comment states that ties count as half. **RESOLVED**
- **Q:** Why is no interpolation used for average precision? **A:** The function's comment states that precision at every threshold is weighed by the relevant rows that it adds, and nothing is interpolated. **RESOLVED**

## Referenced by

[[test/Kit/MetricReferenceTest]]
