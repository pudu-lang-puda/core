---
type: module
path: "@root/src/Kit/Classical/Selection/Search.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, selection, search, grid]
aliases: [Search, Kit.Classical.Selection.Search]
---

# Search

> `@Kit.Classical.Selection.Search`: cross-validated scores and a grid search over candidate settings.

## Purpose

Scores an estimator on held-out folds, and picks the candidate with the best mean score. The score function belongs to the caller. Anything learned from data, scaling included, is fitted inside the trainer. It then sees only the rows of its fold, and nothing of the test rows leaks into the fit.

## Interface

### Signatures

```pudu
export type Trainer = fn(Table) -> Fallible[Predictor]
export type Score = fn(Array[Float64], Array[Float64]) -> Fallible[Float64]
export type Direction = Higher | Lower
export type Search[S] = { best: S, bestScore: Float64, scores: Array[Float64] }

export fn crossValidate(table: &Table, folds: &Array[Fold], trainer: Trainer, score: Score) -> Fallible[Array[Float64]]
export fn searchGrid[S](table: &Table, folds: &Array[Fold], candidates: &Array[S], trainerOf: fn(S) -> Trainer, score: Score, direction: Direction) -> Fallible[Search[S]]
export fn combinations(axes: &Array[Array[Float64]]) -> Array[Array[Float64]]
```

`Fold` is defined in [[src/Kit/Classical/Selection/Folds]]. `Predictor` is defined in [[src/Kit/Classical/Data/Table]].

### Governance

- `crossValidate` answers the score of every fold, in the order of the folds. For each fold it builds the training table with `pick`, calls the trainer on it, predicts the test features, and scores the predictions against the test targets.
- The trainer receives the training table only. Scaling and encoding fitted on the data, such as [[src/Kit/Classical/Prepare/Scaling]] and [[src/Kit/Classical/Prepare/OneHot]], must be fitted inside the trainer.
- An empty list of folds is refused with `InvalidArgument`. An empty training or test part is refused by `pick` with `InvalidArgument`.
- `searchGrid` scores each candidate by `crossValidate` with `trainerOf(candidate)`, then takes the mean of the fold scores. A mean that is not finite is refused with `UndefinedResult`, and the message names the candidate.
- `searchGrid` answers the candidate with the best mean, that mean as `bestScore`, and the mean of every candidate in order as `scores`.
- `Higher` prefers the larger mean. `Lower` prefers the smaller one. A tie, under either direction, keeps the earlier candidate.
- An empty candidate list is refused with `InvalidArgument`.
- `combinations` answers every combination with one value from each axis. The last axis varies fastest. An empty list of axes answers one empty combination. An empty axis answers no combinations. Nothing is refused.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (the `Predictor` type, `pick`), [[src/Kit/Classical/Selection/Folds]] (the `Fold` type), [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. For `crossValidate`, loop over the folds. Pick the training rows and the test rows. Train, predict, and score.
2. For `searchGrid`, compute the mean of the fold scores for each candidate. Keep the best by `direction`, with ties to the earlier candidate.
3. For `combinations`, start from one empty combination. For each axis, extend every combination by each value of the axis, in order.

## Negative Logic (Prohibited Paths)

- Do NOT fit a scaling or an encoder on the full table before folding. The test rows would shape the training features, and the score would be too optimistic.
- Do NOT pick the best candidate by a score that uses test targets as input to the trainer.

## Edge Cases

- A single candidate is the best by definition, and its scores list has one entry.
- Equal mean scores keep the first candidate, even when `direction` is `Lower`.

## Depth

DEPTH DEEP. Four functions, but one contract: the trainer sees only training rows, and the score is never the estimator's business. Deletion test: each caller would repeat the fold loop, the leak rule, and the tie rule.

## Grill Log

- **Q:** Why does the trainer receive only the training table?
  **A:** A trainer that receives all rows can fit on the test rows. Passing the training table alone makes the leak impossible by construction. _Rejected:_ passing every row with a mask. **RESOLVED**
- **Q:** Why is the score a caller function?
  **A:** The right score depends on the task. A fixed score would fit some tasks and misreport others. _Rejected:_ one built-in score. **RESOLVED**
- **Q:** Why does the earlier candidate win ties under either direction?
  **A:** The order of candidates is the caller's choice, and it is the same on every run. A fixed rule makes the search repeatable. _Rejected:_ a random tie break. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[test/Kit/ClassicalTest]]
