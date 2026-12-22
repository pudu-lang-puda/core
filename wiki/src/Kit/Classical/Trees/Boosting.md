---
type: module
path: "@root/src/Kit/Classical/Trees/Boosting.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, trees, boosting, gradient]
aliases: [Boosting, Kit.Classical.Trees.Boosting]
---

# Boosting

> `@Kit.Classical.Trees.Boosting`: gradient boosting with regression trees, one Newton-scaled value per leaf.

## Purpose

Each round grows a tree on the current residuals and adds it to the running score. The loss decides the start value, the link, and the curvature. Those facts sit in one table, so a new loss adds one entry.

## Interface

### Signatures

```pudu
export type Loss = SquaredLoss | LogisticLoss
export type BoostingSettings = { rounds: Int, rate: Float64, tree: TreeSettings }
export type Boosting = { loss: Loss, start: Float64, rate: Float64, trees: Array[Tree] }

export fn fitBoosting(stream: &Stream, table: &Table, loss: Loss, settings: &BoostingSettings) -> Fallible[Boosting]
export fn predictBoosting(model: &Boosting, features: &Tensor) -> Fallible[Array[Float64]]
```

The loss rules are a private constant table, `RULES`, keyed by `Loss`. Each entry holds:

- `start`: the start score, given the mean target. `SquaredLoss` uses the mean. `LogisticLoss` uses the logit of the mean.
- `link`: the answer that a score stands for. `SquaredLoss` is the identity. `LogisticLoss` is the logistic function.
- `bend`: the curvature of the loss, given the answer. `SquaredLoss` is `1.0`. `LogisticLoss` is `answer * (1 - answer)`.
- `binary`: whether the targets must be zero or one. `LogisticLoss` sets it.

### Governance

- `rounds` must be at least one, and `checkTree` checks the tree settings. Either refusal is `InvalidArgument`.
- `rate` must lie above zero and at most one. Any other value is refused with `InvalidArgument`.
- For `LogisticLoss`, the targets must be exactly the classes zero and one. Any other set of values is refused with `InvalidArgument`.
- Each round grows a regression tree on the residuals, that is, the targets less the answers. The stream is carried from round to round; it is not forked per round.
- Each leaf is then set to the sum of its rows' residuals over the sum of their curvatures, which is the mean residual for `SquaredLoss`. A leaf whose curvature sum is zero gets the value zero, because nothing is left to correct there. The score moves by `rate` times the leaf value.
- `predictBoosting` answers the link of the score: the score itself for `SquaredLoss`, and the probability of class one for `LogisticLoss`.
- `predictBoosting` refuses a feature width that differs from the fitted width with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Trees/Tree]], [[src/Kit/Classical/Data/Table]], [[src/Kit/Classical/Linear/Logistic]] (the `sigmoid` link), [[src/Kit/Random/Sources/Stream]], [[src/Kit/Core/Numeric/Elementary]] (the `logit` start), [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. Set the start value from `RULES`. Set every row's score to the start value.
2. For each round:
   1. Compute each row's answer by the link and its curvature by the bend.
   2. Grow a regression tree on the residuals, with the tree settings and the carried stream.
   3. Route the rows to their leaves. For each leaf, sum the residuals and the curvatures.
   4. Set each leaf value to the residual sum over the curvature sum, or to zero when the curvature sum is zero.
   5. Add `rate` times the leaf value to each row's score.
3. Answer the start value, the trees, the rate, and the loss.

## Negative Logic (Prohibited Paths)

- Do NOT fit the leaf values from the tree's own means. The sum over curvatures is the Newton step, and the tree's means would ignore it.
- Do NOT apply the link before the residual. The residual is taken on the answer scale, and the score applies the link when it is read.

## Edge Cases

- `SquaredLoss` has curvature one everywhere, so each leaf value is the mean residual of its rows.
- A logistic table of one class is refused before any round, because its start value would be infinite.

## Depth

DEPTH DEEP. The rule table is the only place loss facts live, and the Newton leaf rule is the only place the step lives. Deletion test: each new loss would repeat the residual, curvature, and leaf rules.

## Grill Log

- **Q:** Why is each leaf the residual sum over the curvature sum and not the mean residual?
  **A:** That is the Newton step for the loss. It moves further where the curvature is small and the residual is large. _Rejected:_ the mean residual, which ignores curvature. **RESOLVED**
- **Q:** Why is the loss a table and not a match?
  **A:** The loss is a closed sum type, and the unit keeps such facts in a constant table. A new loss then adds one entry. _Rejected:_ a match that re-derives the residual per call. **RESOLVED**
- **Q:** Why is a leaf with zero curvature set to zero?
  **A:** Certain answers have no curvature left, so the leaf has no step to take. Zero leaves the score unchanged there. _Rejected:_ refusing the fit, which would stop boosting on data whose answers are already certain. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Trees/Tree]]
- [[test/Kit/ClassicalTest]]
