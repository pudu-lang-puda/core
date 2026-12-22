---
type: test
path: "@root/test/Kit/AttentionMaskTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, attention, masks, causal, padding]
---

# AttentionMaskTest

Qualification suite for the attention masks. A hidden key must change nothing: a causal step must equal full attention over its prefix, padded steps must equal a shorter sequence in value and gradient, a step that sees no key must read zero, and a transformer decoder must not read later targets. The file holds one suite, `AttentionMask`, with one test case, "hidden keys change nothing". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Every claim is a `Claim` record: a name, and whether the behaviour was seen. A claim that fails outright reports its failure message. Each claim runs on sequences of width `4` with two heads, a dropout rate of zero, and `Float64` values. The inputs are sine ramps, so the values are distinct.

Two values count as equal when they differ by less than `1e-12`.

## Claims

| Claim | Check |
| ----- | ----- |
| A causal step equals full attention over its prefix | Step `n` of a causal run over four steps equals step `n` of a plain run over its first `n + 1` steps. |
| Padding equals absence, in value and gradient | A padded run over four steps with the last two padded equals a run over the first two steps, and the gradient of the first two steps matches. The gradient of the padded steps is zero. |
| A step that sees nothing reads zero | A causal run whose first key is hidden reads zero at step zero, and its later steps equal a run over the remaining steps. |
| A decoder hides later targets and honours padding | A transformer's first two decoder steps are unchanged when the third target is replaced. Padding on the source and the target leaves the visible steps as if the padding were absent. |

## Refusals

`refusals` runs two calls that must be refused. A call that is accepted is listed as a failure.

| Call | Refusal |
| ---- | ------- |
| A padding mask over three keys for a two-step input | Refused with `ShapeMismatch`. |
| A padding mask of numbers | Refused with `InvalidArgument`. |

## Rules

The rules are built by `Rules.schema` over the `MaskFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `unseen` | `unseen` | Every claim is seen. |
| `accepted` | `accepted` | Every mask that does not fit the keys is refused. |

## Diagnostic

Each unseen claim and each accepted refusal is written to the error stream as one line that names the claim or the call. A failed claim writes its failure message.

## Scope

- The suite reaches attention through [[src/Kit/Nn/Attention/Attention]], the mask rule through [[src/Kit/Nn/Attention/Masks]], and the transformer through [[src/Kit/Nn/Recurrent/TransformerModules]].
- It differentiates through [[src/Kit/Autograd/Engine/Backward]] and uses the streams of [[src/Kit/Random/Sources/Stream]].

## Grill Log

- **Q:** Why compare a masked run with a shorter unmasked run, rather than with fixed numbers?
  **A:** A hidden key must change nothing, so the shorter run is the exact reference. The two runs share parameters, so the comparison isolates the mask. _Rationale:_ the claim is about absence, and absence is the shorter sequence. **RESOLVED**
- **Q:** Why check the gradient as well as the value?
  **A:** A hidden key can keep its value right while still passing gradient. The check that padded steps have zero gradient catches that. _Rationale:_ the claim covers value and gradient together. **RESOLVED**
- **Q:** Why does a decoder claim replace the third target rather than remove it?
  **A:** Replacing it keeps the sequence length fixed, so only the visibility of later steps differs. _Rationale:_ a causal decoder must give the same first steps whatever the later targets are. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Attention/Masks]]
