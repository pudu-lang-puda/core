---
type: test
path: "@root/test/Kit/RecordedLossTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, losses, autograd, gradient-check]
---

# RecordedLossTest

Qualification suite for the recorded losses. Each recorded loss must answer the value of its plain twin, and its gradient must agree with central differences. Arguments outside a loss's domain must be refused. The file holds one suite, `RecordedLoss`, with one test case, "recorded losses train what they measure". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each loss is one `Pair` record: a name, the recorded loss, the plain loss, the inputs, and the number of leading inputs that are differentiated. The inputs are fixed sine ramps, so the run repeats exactly.

A value matches when it differs from the plain loss by less than `1e-12`. A slope matches when it differs from the central difference by less than `1e-7`. The central difference uses a step of `1e-5` on each element of each differentiated input.

## Pairs

| Loss | Plain twin | Differentiated inputs |
| ---- | ---------- | --------------------- |
| `smoothL1` at beta `0.7` | smooth L1 loss | prediction and target |
| `nll` | negative log-likelihood | log-probabilities |
| `poissonNll` of logs | Poisson loss with log input | log-rates |
| `poissonNll` of rates at floor `0.01` | Poisson loss with rate input | rates |
| `gaussianNll` at floor `0.6` | Gaussian loss | input, target, and variance |
| `hingeEmbedding` at margin `1` | hinge embedding loss | input |
| `marginRanking` at margin `0.3` | margin ranking loss | both sides |
| `softMargin` | soft margin loss | input |
| `focal` at alpha `0.25` and gamma `2` | binary focal loss | logits |
| `cosineEmbedding` at margin `-0.95` | cosine embedding loss | both vectors |
| `multiMargin` at `p` of `1` | multi-class margin loss | scores |
| `multiMargin` at `p` of `2` | multi-class margin loss | scores |

## Refusals

`refusals` runs eight calls that must be refused. A call that is accepted is listed as a failure.

| Call | Refusal |
| ---- | ------- |
| Soft margin on inputs of different shapes | Refused with `ShapeMismatch`. |
| Negative log-likelihood with a class past the last | Refused with `OutOfBounds`. |
| Multi-class margin with a class that is not whole | Refused with `InvalidArgument`. |
| Multi-class margin of order three | Refused with `InvalidArgument`. |
| Smooth L1 with an undefined beta | Refused with `InvalidArgument`. |
| Focal loss with an undefined gamma | Refused with `InvalidArgument`. |
| Poisson loss of rates with a negative rate | Refused with `InvalidArgument`. |
| Gaussian loss with an undefined floor | Refused with `InvalidArgument`. |

## Rules

The rules are built by `Rules.schema` over the `LossFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `differing` | `differing` | Every value and every slope agrees with the plain loss and the central difference. |
| `accepted` | `accepted` | Every argument outside the domain is refused. |

## Diagnostic

A value that differs from its twin is reported with the value it answers and the value expected. A slope that differs from the central difference is reported with both slopes. A slope that is not drawn at all is reported as such, and a pair that fails outright reports its failure message.

## Scope

- The recorded losses are in [[src/Kit/Nn/Losses/Recorded]].
- The plain twins are in [[src/Kit/Nn/Losses/Functional]] and [[src/Kit/Nn/Losses/Ranking]], and the Huber loss in [[src/Kit/Nn/Losses/Regression]].
- Gradients come from [[src/Kit/Autograd/Engine/Backward]].

## Grill Log

- **Q:** Why compare against central differences, rather than only against closed forms?
  **A:** A recorded gradient can be wrong while its value is right, and a closed form for each loss would repeat the same algebra. Central differences check the recorded slope against the value alone. _Rationale:_ the claim is that each loss trains what it measures. **RESOLVED**
- **Q:** Why do the focal and multi-margin inputs use fixed flags and classes?
  **A:** A class index or a flag is a constant of the loss, so each pair uses one fixed set. The pairs that differentiate the scores or logits are the ones that test slopes. _Rationale:_ the loss doc states that classes and sides receive no gradient. **RESOLVED**
- **Q:** Why is the Poisson rate pair given a floor of `0.01`?
  **A:** The rate case takes a logarithm of the rate plus the floor, so the floor keeps the argument inside its domain. _Rationale:_ the rates in the pair are positive and the floor is the stated `eps`. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Losses/Recorded]]
