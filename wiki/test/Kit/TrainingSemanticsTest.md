---
type: test
path: "@root/test/Kit/TrainingSemanticsTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, nn, optim, losses, clipping, training]
---

# TrainingSemanticsTest

> `@Test.Kit.TrainingSemanticsTest`: qualification for training arithmetic at its edges: dropped attention weights, batch-norm running variance, KL divergence at zero targets, integer class targets, clipping of huge, infinite, and NaN gradients, Muon dtype and validation, averaged descent, and parameter-state group counts, with success and failure cases.

## Contract

The suite runs seven fact groups, each checked by a `Rules` schema: `attention`, `norm`, `losses`, `clipping`, `muon`, `averaging`, and `groups`. Each failing line names the case and the values that differ.

- **Success, dropped attention weights:** with dropout in training, a dropped probability is exactly zero in the attention weights, so the dropped weight contributes nothing to the context. With dropout zero the probabilities equal the plain softmax.
- **Success, unbiased running variance:** batch norm in training normalizes with the biased variance and writes the unbiased variance, times `n / (n - 1)`, into `running_var`. With one value per channel the update stays finite.
- **Success, KL divergence at zero targets:** a zero target adds exactly zero to the value and to the gradient, even when its log-probability is minus infinity.
- **Failure, KL targets:** a negative or NaN target is refused with `InvalidArgument`.
- **Success, integer classes:** `crossEntropyIndices` and `nllLoss` accept integer class indices in range and agree with the one-hot form.
- **Failure, class targets:** a non-integer or NaN class target is refused with `InvalidArgument`; an integer outside the classes stays `OutOfBounds`.
- **Success, huge and infinite gradients:** a gradient with a huge finite element clips to the threshold without overflow. `Value` clamps an infinite element to the threshold.
- **Failure, non-finite norms and NaN:** `clipGradNorm`, `GlobalNorm`, and `PerTensorNorm` refuse a non-finite norm with `InvalidArgument`; `Value` refuses a NaN element with `InvalidArgument`; `getTotalNorm` refuses a NaN `p`.
- **Success, Muon dtype:** an updated parameter keeps its own dtype.
- **Failure, Muon configuration:** each breach of `OPT0401` to `OPT0404` is reported by `validateMuon` with its rule code, and `apply` refuses the same configuration.
- **Success, averaged descent:** `asgdStep` shrinks the parameter by `1 - lambd * eta` before it moves against the gradient by `eta`, and matches the closed form.
- **Failure, averaged descent scalars:** a `lr` that is not finite and positive, or a `lambd`, `alpha`, or `t0` that is not finite and non-negative, is refused with `InvalidArgument`.
- **Success, zero learning rate:** a step at rate zero leaves every parameter unchanged.
- **Failure, state of another group count:** `loadStateDict` refuses a state whose parameter group count, or whose `groupRates` length, differs from the config.

## Grill Log

- **Q:** Why check dropped attention weights in the probabilities rather than the scores? **A:** A score masked to zero keeps an ordinary weight after softmax, so only the probabilities show that a drop is exact. **RESOLVED**
- **Q:** Why check both the biased normalization and the unbiased running variance in one case? **A:** Both definitions live in one layer, and checking them together stops one from silently replacing the other. **RESOLVED**
- **Q:** Why test a zero target whose log-probability is minus infinity? **A:** That is the only input where a naive product gives NaN, so it is the case the masking must handle. **RESOLVED**
- **Q:** Why check the Muon rule codes as well as the refusal? **A:** A refusal alone does not show which breach was reported. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Nn/Attention/Attention]], [[src/Kit/Nn/Layers/Norm]], [[src/Kit/Nn/Losses/Classification]], [[src/Kit/Nn/Losses/Functional]], [[src/Kit/Nn/State/Utils]], [[src/Kit/Optim/Clipping/Gradients]], [[src/Kit/Optim/Engine/Muon]], [[src/Kit/Optim/Engine/SecondOrder]], [[src/Kit/Optim/Groups/Parameters]], [[src/Kit/Optim/Engine/FunctionalOptim]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Attention/Attention]]
- [[src/Kit/Nn/Layers/Norm]]
- [[src/Kit/Nn/Losses/Classification]]
- [[src/Kit/Nn/Losses/Functional]]
- [[src/Kit/Nn/State/Utils]]
- [[src/Kit/Optim/Clipping/Gradients]]
- [[src/Kit/Optim/Engine/Muon]]
- [[src/Kit/Optim/Engine/SecondOrder]]
- [[src/Kit/Optim/Groups/Parameters]]
- [[src/Kit/Optim/Engine/FunctionalOptim]]
