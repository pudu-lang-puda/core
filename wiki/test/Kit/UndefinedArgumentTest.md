---
type: test
path: "@root/test/Kit/UndefinedArgumentTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, nn, optim, tensor, research, refusal, nan]
---

# UndefinedArgumentTest

> `@Test.Kit.UndefinedArgumentTest`: a setting that is not a number is refused by each range check, and a setting inside the range is accepted by the same checks.

## Principle

Each call receives NaN where a range-checked setting belongs. A call is recorded as answered when it returns a value. The suite passes when no call answers, and when a second group of calls with defined settings all answer. The NaN value is `0.0 / 0.0`.

## Cases

| Units | Calls | Undefined setting refused |
| ----- | ----- | ------------------------- |
| [[src/Kit/Nn/Layers/ConvExt]], [[src/Kit/Nn/Layers/DropoutExt]], [[src/Kit/Nn/Layers/Functional]], [[src/Kit/Nn/Layers/FunctionalExt]], [[src/Kit/Nn/Layers/GridAndPool]], [[src/Kit/Nn/Layers/PadOps]] | dropout, dropout1d, dropout3d, alphaDropout, the lp pools, celu, softplus, the shrinks, the instance norms, gumbelSoftmax, pairwiseDistance | The dropout probability, pool exponent, activation scale, epsilon, temperature, or distance order. |
| [[src/Kit/Nn/Losses/Functional]], [[src/Kit/Nn/Losses/Ranking]] | smoothL1Loss, gaussianNllLoss, focalLoss, huberLoss | The beta, epsilon, gamma, or delta. |
| [[src/Kit/Nn/State/Pruning]], [[src/Kit/Nn/State/Utils]] | l1Unstructured, randomUnstructured, lnStructured, randomStructured | The pruned fraction or the norm order. |
| [[src/Kit/Tensor/Compose/Combine]], [[src/Kit/Tensor/Compose/ShapeOps]], [[src/Kit/Tensor/Construct/Factories]], [[src/Kit/Tensor/Ops/Access]], [[src/Kit/Tensor/Ops/Bitwise]], [[src/Kit/Tensor/Ops/FinalExt]], [[src/Kit/Tensor/Ops/LinalgEx]], [[src/Kit/Tensor/Ops/LinalgExt]], [[src/Kit/Tensor/Ops/Signal]], [[src/Kit/Tensor/Ops/Spectral]], [[src/Kit/Tensor/Ops/TensorOps]] | cdist, multinomial, logspace, dist, renorm, lobpcg, matrixRank, pinv, vectorNorm, melFilterbank, fftfreq, rfftfreq, kaiserWindow, nanquantile | The order, base, tolerance, frequency bounds, window beta, or quantile. |
| [[src/Kit/Optim/Engine/AdvancedOpt]], [[src/Kit/Optim/Engine/SecondOrder]], [[src/Kit/Optim/Schedule/Advanced]], [[src/Kit/Research/Probabilistic/Distributions]], [[src/Kit/Research/Learning/Paradigms]] | emaUpdate, lbfgsStep, the schedules, the distribution parameters, infoNceLoss | The decay, learning rate, schedule scalars, scales, rates, or temperature. |

The same checks are called with defined settings, such as `celu` with alpha 1.0 and `fftfreq` with spacing 0.5. Those calls must answer.

## Rules

The rules are built by `Rules.schema` over the `UndefinedFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `answered` | `answered` | No call returns a value. The list is empty. |
| `defined` | `defined` | Every call with a defined setting returns a value. |

## Referenced by

- [[test/Kit/_MOC]]
