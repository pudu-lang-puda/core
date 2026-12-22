---
type: module
path: "@root/src/Kit/Nn/Losses/Recorded.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, losses, autograd, tape]
aliases: [Recorded, Kit.Nn.Losses.Recorded]
---

# Recorded

> `@Kit.Nn.Losses.Recorded`: losses on the tape that answer the same mean as their plain twins.

## Purpose

Each loss here is built from recorded operations, so its value is a tape variable of rank zero and its gradient follows by reverse-mode differentiation. Every loss is a mean over its elements or its rows, and its value matches the plain loss of the same name in the loss modules. Gradients reach every input that is not a class index or a side sign. Comparisons select a branch and carry no gradient, so a loss with a corner takes the slope of the branch it is on.

## Interface

### Signatures

```pudu
export fn smoothL1(tape: &Tape, prediction: &Var, target: &Var, beta: Float64) -> Taped[Var]
export fn nll(tape: &Tape, logProbabilities: &Var, classes: &Var) -> Taped[Var]
export fn poissonNll(tape: &Tape, input: &Var, target: &Var, logInput: Bool, eps: Float64) -> Taped[Var]
export fn gaussianNll(tape: &Tape, input: &Var, target: &Var, variance: &Var, eps: Float64) -> Taped[Var]
export fn hingeEmbedding(tape: &Tape, input: &Var, sides: &Var, margin: Float64) -> Taped[Var]
export fn marginRanking(tape: &Tape, left: &Var, right: &Var, sides: &Var, margin: Float64) -> Taped[Var]
export fn softMargin(tape: &Tape, input: &Var, sides: &Var) -> Taped[Var]
export fn focal(tape: &Tape, logits: &Var, flags: &Var, alpha: Float64, gamma: Float64) -> Taped[Var]
export fn cosineEmbedding(tape: &Tape, left: &Var, right: &Var, sides: &Var, margin: Float64) -> Taped[Var]
export fn multiMargin(tape: &Tape, scores: &Var, classes: &Var, p: Float64, margin: Float64) -> Taped[Var]
```

### Governance

- Inputs of one loss must share a shape. A mismatch is refused with `ShapeMismatch`, naming the loss.
- `smoothL1` is the Huber loss of `prediction` and `target` at `beta`, divided by `beta`.
- `nll` takes log-probabilities `[rows, classes]` and classes `[rows]`. Each class must be a whole number in `[0, classes)`. A value that is not whole is refused with `InvalidArgument`, and a class outside the range with `OutOfBounds`. The loss is the negated mean of the picked log-probabilities.
- `poissonNll` with `logInput` treats the input as log-rates, so the rate is `exp(input)`. Otherwise the input is a rate, and each rate must satisfy `input + eps > 0`, or the call is refused with `InvalidArgument`. The loss is the mean of `rate - target * log(rate)`, with `log(input + eps)` for the rate case.
- `gaussianNll` refuses an `eps` that is not positive. A variance below `eps` counts as `eps`. The loss is one half of the mean of `log(variance) + (input - target)^2 / variance`, without the constant.
- `hingeEmbedding` takes the input where the side is not negative, and `relu(margin - input)` elsewhere, then takes the mean.
- `marginRanking` takes the mean of `relu(margin - sides * (left - right))`.
- `softMargin` takes the mean of `softplus(-sides * input)`.
- `focal` refuses a non-finite `alpha` and a `gamma` that is negative or NaN, with `InvalidArgument`. A flag of at least `0.5` marks a positive. The loss is the mean of `share * (1 - p)^gamma * -ln(p)`, where `p` is the chance of the true flag and `share` is `alpha` for positives and `1 - alpha` for negatives.
- `cosineEmbedding` needs vectors `[n, d]` and sides `[n]`, or refuses with `ShapeMismatch`. Same-side rows give `1 - cosine`. Opposite-side rows give `relu(cosine - margin)`. The product of squared norms is floored at `1e-24` before the square root.
- `multiMargin` accepts `p` of exactly `1` or `2`, and refuses any other value with `InvalidArgument`. The true-class entries of each row contribute zero. The loss is the mean of `relu(margin - (x_true - x_j))^p` over every entry of `[rows, classes]`.

### Linkage

- **Requires:** [[Regression]] (`huber`), [[Tape]], [[Arith]], [[Select]], [[Smooth]], [[Structure]], [[Create]], [[Elementwise]], [[Tensor]], [[Error]], [[Shape]].
- **Consumed by:** [[test/Kit/RecordedLossTest]].

## Algorithm

1. Each loss checks its shapes with `matched` or its own shape rule, before any operation is recorded.
2. Class indices are read from the values of the class tensor and checked with `classesOf`.
3. `pick` reshapes the scores to a flat vector and gathers each row's class position, `row * classes + class`.
4. Branch selection uses `Select.holds` to build a mask, then `Select.choose` picks the branch. The mask is not differentiated.
5. Smooth terms use `Smooth.softplus` and `Smooth.sqrt`. Focal and cosine terms are built from these and from `Arith` operations.
6. The final step is `Structure.mean` over the elements or rows, or a scalar scale for `smoothL1`, `gaussianNll`, and the sign in `nll`.

## Negative Logic (Prohibited Paths)

- Do NOT take a gradient with respect to class indices or sides. They are constants of the loss.
- Do NOT accept a non-whole class index. It would select a position that does not exist.
- Do NOT use a sign of a margin or a flag outside its defined domain. `focal` and `gaussianNll` refuse those values.
- Do NOT compute a rate's logarithm when the rate is not above `-eps`.

## Edge Cases

- A rate at or below `-eps` in `poissonNll` is refused. A rate of zero with `eps` positive is accepted and uses `log(eps)`.
- A variance at or below `eps` in `gaussianNll` is replaced by `eps` in the value and in the slope.
- A cosine pair with a zero vector uses the floored product of norms, so the value stays finite.
- `multiMargin` with `p` of `2` squares every non-zero term, and the true-class term is zero before the square is taken.

## Depth

DEPTH DEEP. Each recorded loss follows the same pattern of shape check, index read, selection, and mean, and the shared helpers `matched`, `classesOf`, `pick`, `atLeast`, and `shortfall` live here. Deletion test: each loss would repeat its own index validation and its own branch selection.

## Grill Log

- **Q:** Why does a loss with a corner take the slope of the branch it is on? **A:** The comparison that picks the branch is built with `Select.holds` and carries no gradient, so only the chosen branch is differentiated. _Rationale:_ the module doc states that comparisons select a branch and carry no gradient. **RESOLVED**
- **Q:** Why are class indices refused when they are not whole numbers? **A:** `classesOf` requires each value to be finite and equal to its floor, and then to lie in `[0, classes)`. _Rationale:_ a fractional class has no row position to gather from. **RESOLVED**
- **Q:** Why does a Poisson rate need to lie above `-eps`? **A:** The rate case takes `log(input + eps)`, which is defined only when `input + eps > 0`. _Rationale:_ the check runs before the logarithm is recorded, so the refusal names the bound. **RESOLVED**

## Referenced by

[[test/Kit/RecordedLossTest]]
