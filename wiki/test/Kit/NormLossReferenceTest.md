---
type: test
path: "@root/test/Kit/NormLossReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, normalization, losses, recurrence, reference]
---

# NormLossReferenceTest

Qualification suite for normalizations, losses, and recurrent cells. The file holds one suite, `NormLossReference`, with one test case, "normalizations, losses, and cells answer independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by family.

| Group | Covers |
| ----- | ------ |
| `norms` | Instance normalization in two and three dimensions, native layer, group, and batch normalization in training and in evaluation, batch statistics and their inverse deviations, the element transform, the running update of mean and variance, gathered statistics with and without counts, the backward element transform, the reduced sums that feed it, and the gradients of scale and shift. Also the evaluation-time fusion of a convolution and a linear layer with batch normalization. |
| `losses` | `l1Loss`, `mseLoss`, `huberLoss`, Poisson negative log-likelihood from logarithms and from rates, `gaussianNllLoss`, `hingeEmbeddingLoss`, `softMarginLoss`, `klDiv` from probabilities and from logarithms, `tripletMarginWithDistanceLoss`, `linearCrossEntropy`, and `ctcLoss` with a repeated label and with the last class as blank. |
| `cells` | The tanh and relu recurrent cells, their outputs and last states, and `quantizedGruCell`. |

## Refusals

`refusals` runs four calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| A mean-squared loss of unmatched shapes | Refused. |
| A connectionist temporal loss with a label outside the classes | Refused. |
| A connectionist temporal loss with more labels than steps | Refused. |
| A linear cross-entropy with a class outside the weights | Refused. |

## Tolerance

A value agrees when it equals the expected value, or when `|found - expected| <= 1e-12 * scale`. The scale is the largest magnitude among that record's reference values, and it is at least one. NaN agrees with NaN only. The shape must match exactly.

## Rules

The rules are built by `Rules.schema` over the `ReferenceFacts` record, which holds two lists of lines.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `mismatches` | `mismatches` | Every call answers its reference values and shape. |
| `refusals` | `refusals` | Every call outside the domain of its operation is refused. |

## Diagnostic

Each mismatch, and each refusal that was answered, is written to the error stream as one line that names the call, the answer found, and the expected answer. A call whose record itself failed reports the failure message in place of the answer.

## Scope

- The suite reaches the operations through [[src/Kit/Nn/Layers/Norm]], [[src/Kit/Nn/Layers/BatchNormOps]], [[src/Kit/Nn/Losses/Functional]], [[src/Kit/Nn/Losses/Ranking]], [[src/Kit/Nn/Layers/FunctionalFinal]], [[src/Kit/Nn/Layers/FunctionalSurface]], [[src/Kit/Nn/Recurrent/RnnSurface]], and [[src/Kit/Nn/State/Pruning]].
- Not covered: every loss in the unit. The suite checks the groups listed above.

## Grill Log

- **Q:** Which calls must the refusals group answer with a refusal?
  **A:** The four calls in the refusals table: a mismatched mean-squared loss, a connectionist loss with a label outside the classes, one with more labels than steps, and a linear cross-entropy with a class outside the weights. **RESOLVED**
- **Q:** How is a NaN reference matched?
  **A:** Only by a NaN answer. A NaN compares false to everything, so the agreement test checks NaN on its own. **RESOLVED**
- **Q:** Where does the tolerance scale come from?
  **A:** The largest magnitude among the record's reference values, and at least one, as in the other reference suites. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Layers/Norm]]
- [[src/Kit/Nn/Losses/Functional]]
- [[src/Kit/Nn/Recurrent/RnnSurface]]
