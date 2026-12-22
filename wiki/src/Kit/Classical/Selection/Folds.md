---
type: module
path: "@root/src/Kit/Classical/Selection/Folds.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, selection, folds, cross-validation]
aliases: [Folds, Kit.Classical.Selection.Folds]
---

# Folds

> `@Kit.Classical.Selection.Folds`: splits of row indices into train and test parts, plain and stratified.

## Purpose

Cross-validation needs splits in which every row is tested once. Stratified folds keep each class in equal share in every fold, so a rare class is never missing from a test part.

## Interface

### Signatures

```pudu
export type Fold = { train: Array[Int], test: Array[Int] }

export fn folds(stream: &Stream, rows: Int, count: Int) -> Fallible[Array[Fold]]
export fn stratifiedFolds(stream: &Stream, targets: &Array[Float64], count: Int) -> Fallible[Array[Fold]]
```

### Governance

- `count` must be at least two and at most the number of rows. Any other value is refused with `InvalidArgument`.
- `folds` shuffles the row indices with the stream, then deals them into `count` test parts. The parts differ in size by at most one.
- Every row is in exactly one test part. Its train part is every other row. Both parts are in ascending order.
- `stratifiedFolds` treats each distinct target value as a class. It shuffles the rows of each class, joins the classes in ascending order, then deals the joined order to the folds in turn. The deal does not restart at each class, so the fold sizes also differ by at most one.
- In a stratified split, the counts of each class in the test parts differ by at most one between folds.
- `stratifiedFolds` refuses a count below two, and an empty list of targets, with `InvalidArgument`. A class with fewer rows than `count` is refused with `InvalidArgument`, because a fold would hold none of it.
- The stream is read, not advanced. Each call with the same stream gives the same folds.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (`classesOf`, `atLeast`), [[src/Kit/Random/Sources/Stream]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Selection/Search]], [[test/Kit/ClassicalTest]].

## Algorithm

1. Build the index list `0` to `rows - 1`, and shuffle a copy of it with the stream.
2. Deal the shuffled list by position: position `p` goes to fold `p mod count` as test. Every other row is train.
3. For `stratifiedFolds`, group the indices by class, shuffle each group, join the groups in class order, and deal the joined list in the same way.

## Negative Logic (Prohibited Paths)

- Do NOT split without shuffling. A table in sorted order would give folds that differ systematically.
- Do NOT let a class miss a fold. A fold without a class scores that class with no evidence.

## Edge Cases

- `count` equal to the row count gives one-row test parts.
- A class with exactly `count` rows is placed one per fold.

## Depth

DEPTH MODERATE. Two functions that share one dealing rule. Deletion test: each caller would reshuffle and reslice, and the partition property would be checked in several places.

## Grill Log

- **Q:** Why are the rows shuffled before the split?
  **A:** Sorted data gives folds that differ by position. Shuffling makes each fold a fair sample. _Rejected:_ contiguous blocks. **RESOLVED**
- **Q:** Why does the deal continue across classes?
  **A:** Restarting at each class would give the first folds an extra row for every class, and the fold sizes would drift apart. _Rejected:_ restarting the deal per class. **RESOLVED**
- **Q:** Why is a class with too few rows refused?
  **A:** One fold would then have no example of that class to score. The caller must choose fewer folds or gather more rows. _Rejected:_ merging the class into another. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Selection/Search]]
- [[test/Kit/ClassicalTest]]
