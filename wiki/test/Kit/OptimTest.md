---
type: module
path: "@root/test/Kit/OptimTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, test, qualification, optim]
aliases: [OptimTest, Kit.OptimTest]
---

# OptimTest

> `/** @Test.Optim.Suite — schedules, clipping, parameter groups, and all ten optimizers agree with hand-derived values and stable rule codes */`

## Purpose

The optimization suite. It checks learning-rate plans and validation codes, all three gradient clipping modes with frozen exclusion, hyperparameter and group validation and assignment, optimizer metadata, state initialization, each update rule on a fixed scalar parameter, repeated steps, frozen skips, and configuration refusal.

## Interface

### Signatures

```pudu
module Kit.OptimTest

type RatesFacts = { kinds: Int, constant: Array[Float64], step: Array[Float64], exponential: Array[Float64], cosine: Array[Float64], warmup: Array[Float64], validation: Array[Str], checkedCode: Str }
type ClippingFacts = { kinds: Int, global: Array[Float64], globalMeasure: Float64, globalFrozen: Array[Float64], perTensor: Array[Float64], perTensorMeasure: Float64, perTensorFrozen: Array[Float64], clamped: Array[Float64], clampedMeasure: Float64, clampFrozen: Array[Float64], below: Array[Float64], belowMeasure: Float64, orderPreserved: Bool, frozenPreserved: Bool, validation: Array[Str], clipErrorCode: Str }
type ParametersFacts = { defaults: Array[Float64], defaultValid: Bool, hyperCodes: Array[Str], groupCodes: Array[Str], assignmentNames: Array[Str], assignmentRates: Array[Float64], baseFallback: Float64, baseErrorCode: Str, groupsErrorCode: Str }
type OptimizerFacts = { algorithms: Int, names: Array[Str], decoupled: Array[Bool], emptyStep: Int, emptySlots: Bool, params: Array[Float64], firstSlots: Array[Float64], secondSlots: Array[Float64], stepAfter: Int, momentumSecondParam: Float64, momentumSecondSlot: Float64, adamSecondParam: Float64, adamSecondFirst: Float64, adamSecondSecond: Float64, frozenSkipped: Bool, missingGradCode: Str, shapeCode: Str, configHyperCode: Str, configGroupCode: Str, createInvalidCode: Str, applyInvalidCode: Str, createValid: Bool }

fn main() -> Int
```

### Governance

- Rate checks pin constant, step, exponential, cosine, and warmup-cosine values at selected steps including negative-step clamping, floor division, clamping at minimum, and warmup boundaries; rule codes `OPT0101`–`OPT0106` are each exercised and `checked` refuses with `AI0102`.
- Clipping checks use a store with trainable tensors of norms `5` and `12` plus a frozen tensor of norm `20`; global norm is `13` (frozen excluded), per-tensor largest measure is `12`, value clamp measures `12`, and frozen values never change.
- Parameter checks pin `DEFAULT`, all six hyper rules `OPT0301`–`OPT0306`, group rules `OPT0310`/`OPT0311`, first-match prefix assignment with dot boundaries, empty-prefix fallback, and base fallback.
- Optimizer checks pin algorithm order and metadata, empty state, all ten first-step parameter updates and slot values for `learningRate 0.1`, `weightDecay 0.1`, `momentum 0.5`, `beta1 0.5`, `beta2 0.5`, `epsilon 0.1`, repeated Momentum and Adam steps, LAMB zero-weight trust fallback, frozen parameter skipping, missing gradient and shape errors, and configuration codes `OPT0300`, `OPT0310`.
- Every fact field is checked by a named `Rules.check` inside its schema.

### Linkage

- **Requires:** [[src/Kit/Optim/Schedule/Rates|Rates]], [[src/Kit/Optim/Clipping/Gradients|Gradients]], [[src/Kit/Optim/Groups/Parameters|Parameters]], [[src/Kit/Optim/Engine/Optimizers|Optimizers]], [[src/Kit/Nn/State/Store|Store]], [[src/Kit/Core/Validation/Rules|Rules]], [[src/Kit/Core/Errors/Error|Error]].
- **Consumed by:** `pudu test test`.

## Algorithm

1. Rate facts call constructors, evaluate `rate` at fixed indices, and map `validatePlan` failures to codes.
2. Clipping facts build a named store with frozen `c`, apply each clipping mode, read resulting tensors and measures, and check order and frozen flags.
3. Parameter facts build fixed hyperparameters and groups, call validators and `assign`, and read assigned learning rates.
4. Optimizer facts iterate the algorithm list through `apply` with a fixed single-element parameter and gradient, read updated parameters and state slots, run repeated steps with the returned state, and assert refusal codes from invalid configurations and inputs.
5. `main` runs the fact suites through `Test.suite`, writes failure details, and reports through `Test.report`.

## Negative Logic (Prohibited Paths)

- Do NOT let a frozen gradient affect a norm, measure, update, or slot map.
- Do NOT accept an invalid hyperparameter or group by falling back to defaults.
- Do NOT check only that `apply` returned `Ok`; each optimizer's parameter and slots are asserted.
- Do NOT merge rule codes into success-only checks; each validation code is asserted explicitly.

## Edge Cases

- A negative step index clamps to zero for every schedule.
- Step schedules use floor division for the decay exponent; cosine schedules cap at total.
- Warmup cosine returns `minimum` at and beyond total.
- Lion leaves the second slot unchanged and uses the sign of interpolated momentum.
- LAMB uses trust ratio one when either norm is zero; the zero-weight fixture observes the fallback through a nonzero update direction.
- Frozen parameters are skipped even when their gradient is present, and their names never enter optimizer state slots.

## Depth

DEPTH DEEP. The suite covers all four optim tiers, every exported validator, and all ten optimizer update rules with exact numeric expectations.

## Grill Log

- **Q:** Why test all ten optimizers with the same scalar fixture? **A:** Identical inputs make formula differences visible and let each expected parameter and slot value be hand-derived once. _Rationale:_ a shared fixture isolates the update rule from input setup. _Rejected:_ randomized fixtures per algorithm whose expected values need another oracle. **RESOLVED**
- **Q:** Why include the frozen tensor in every clipping fixture with a larger norm than any trainable tensor? **A:** It proves frozen entries are excluded from both clipping and measurement, not merely left unchanged by accident. _Rationale:_ the reported measure changes if frozen entries leak in. _Rejected:_ only checking frozen values remain unchanged. **RESOLVED**

## Variants

- Rejected: separate test files per tier; four small fact records in one suite share store and hyperparameter helpers while keeping each tier's rules distinct.

## Referenced by

[[test/Kit/_MOC|Test]] · [[src/Kit/Optim/_MOC|Optim]] · [[subsystems/Qualification]]
