---
type: test
path: "@root/test/Kit/OptimizerReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, optim, optimizers, schedules, averaging, reference]
---

# OptimizerReferenceTest

Qualification suite for the optimizer and schedule surface: adaptive steps, sparse Adam, averaged descent, limited-memory curvature, parameter averaging, and learning-rate schedules. The file holds one suite, `OptimizerReference`, with one test. The test passes when a `Rules` schema accepts the collected facts: no claim is broken, and every refusal in the list is made by name.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. Each reference value is written in the test as a plain number. A separate program computes it. NAdam uses explicit weighted sums over the history. The limited-memory step uses dense inverse-curvature updates in exact fractions. The schedules use closed forms.

A value matches when its difference from the reference is at most `1e-12 * (1 + |expected|)`. Steps are taken on a four-value parameter with three gradients, and the schedules are read at steps `0, 1, 4, 5, 7, 16, 19`.

A refusal is checked twice. Its error kind must be `InvalidArgument` or `ShapeMismatch`. Its message must contain the setting that was out of range.

## Claims

One row for each `Claim` in `claims()`.

| Claim | Checks |
| ----- | ------ |
| Adadelta | Three steps at rate `0.5`, decay `0.75`, and floor `1e-3` equal the reference parameter |
| NAdam | Three steps at rate `0.1`, decays `0.75` and `0.875`, floor `1e-3`, and weight decay `0.25` equal the reference parameter |
| Rprop | Three steps with factors `0.5` and `1.5`, step bounds `0.06` and `0.14`, and first steps of `0.1` equal the reference parameter |
| Adafactor | Three steps on a two-by-two matrix at rate `0.1`, decay `0.75`, and floor `1e-3` equal the reference matrix |
| sparse Adam | Three steps at rate `0.1`, decays `0.75` and `0.875`, and floor `1e-3` equal the reference parameter |
| averaged descent | The last parameter and the mean of the averaged iterates, eight values in all, equal the reference |
| limited-memory curvature | Five steps on a three-value quadratic with step `0.25` and a memory of two equal the reference point |
| averaged models | The mean of three models equals the reference mean with a count of three. The exponential average with decay `0.75` equals its reference |
| warm restarts | Cosine warm restarts from base `0.8`, first period four, period multiplier three, and minimum `0.05` equal the reference rates |
| cycles | A triangular cycle between `0.1` and `0.8` with a half cycle of five equals the reference rates |
| one cycle | One cycle with maximum `0.8`, twenty steps, a quarter warm-up, and divisors ten and one hundred equals the reference rates |
| a polynomial | Polynomial decay from `0.8` to `0.1` over sixteen steps with power `1.5` equals the reference rates |
| milestones | Multi-step decay from `0.8` with factor `0.5` at steps four and seven equals the reference rates |
| an exponential | Exponential decay from `0.8` with gamma `0.875` equals the reference rates |
| a line | Linear warm-up from `0.25` to `1.0` over eight steps equals the reference rates |
| a constant | A constant factor of `0.25` for five steps, then the base, equals the reference rates |
| averaging by cosine | Cosine annealing to `0.2` over eight epochs equals the reference rates |
| averaging by line | Linear annealing to `0.2` over eight epochs equals the reference rates |
| one after another | A constant stage, then an exponential stage from step five, equals the reference rates |
| one on another | A constant stage and an exponential stage combined in one chain equal the reference rates |
| a plateau | The rate falls after more than `patience` epochs without gain and never below the floor. An undefined loss counts as no gain. Gains that follow an undefined loss are still seen |

## Refusals

`accepted()` runs each call below. Each call must be refused, and its message must name the setting shown. A call that is not refused is listed as `accepted:` with its name.

| Call | Named in message |
| ---- | ---------------- |
| Adadelta with rate zero | `lr` |
| Adadelta with decay one | `rho` |
| Adadelta with floor zero | `eps` |
| NAdam with an undefined rate | `lr` |
| NAdam with first decay one | `beta1` |
| NAdam with second decay below zero | `beta2` |
| NAdam with negative weight decay | `weightDecay` |
| Rprop with a shrink factor of one | `etaMinus` |
| Rprop with a grow factor of one | `etaPlus` |
| Rprop with minimum step above maximum step | `minStep` |
| Adafactor with an endless rate | `lr` |
| Adafactor with decay zero | `beta2` |
| sparse Adam with decay one | `sparseAdam` |
| limited-memory state of another shape | `shape` |
| averaged model of another shape | `shapes` |
| exponential average with decay `1.5` | `decay` |
| sequential milestones out of order | `milestones` |
| polynomial with an undefined start | `polynomial` |
| polynomial with an endless end | `polynomial` |
| cycle with an endless maximum | `cyclic` |

## Scope

- Adadelta, NAdam, Rprop, and Adafactor steps are in [[src/Kit/Optim/Engine/AdvancedOpt]].
- Sparse Adam, averaged models, and the public step functions are in [[src/Kit/Optim/Engine/Compat]].
- The limited-memory and averaged descent steps are in [[src/Kit/Optim/Engine/SecondOrder]].
- The plateau, polynomial, one-cycle, warm-restart, cyclic, and linear rules are in [[src/Kit/Optim/Schedule/Advanced]].
- The constant, exponential, multi-step, sequential, chained, and averaging schedules are in [[src/Kit/Optim/Schedule/Compat]] and [[src/Kit/Optim/Schedule/Rates]].
- The tensors that carry parameters are in [[src/Kit/Tensor/Storage/Tensor]].

## Grill Log

- **Q:** Why are the multi-step rules computed by explicit weighted sums over the history?
  **A:** A recursion in the package and a recursion in the reference would share any error in the update. Explicit sums over the history share no step with the package. _Rejected:_ comparing a step with a second run of the same step. **RESOLVED**
- **Q:** Why does the limited-memory reference use dense updates in exact fractions?
  **A:** The package keeps a bounded history of pairs. A dense inverse matrix in exact fractions gives the same direction with no rounding. _Rejected:_ a second bounded history, which would repeat the package's method. **RESOLVED**
- **Q:** Why is an undefined loss part of the plateau claim?
  **A:** An undefined loss must not count as a gain, and it must not hide the gains that follow. Only a claim with such losses shows both. _Rejected:_ leaving undefined losses out of the claim. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
