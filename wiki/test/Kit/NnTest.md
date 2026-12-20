---
type: module
path: "@root/test/Kit/NnTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, test, qualification, nn]
aliases: [NnTest, Kit.NnTest]
---

# NnTest

> `/** @Test.Nn.Suite — parameter stores, seeded schemes, layers, composition, attention, recurrence, and losses agree with hand-derived values and stable errors */`

## Purpose

The neural suite. It checks named parameter stores and bindings, seeded initialization schemes, every activation and dropout mode, dense and embedding layers, window geometry, convolution and pooling, all four normalizations, module composition and pass lifecycle, attention and its block, LSTM and GRU recurrences, and every loss family including CTC and metric losses.

## Interface

### Signatures

```pudu
module Kit.NnTest

type StoreFacts = { names: Array[Str], countBefore: Int, upsertedAlpha: Array[Float64], duplicateCode: Str, missingGetCode: Str, replaceShapeCode: Str, freezeUnknownCode: Str, unfreezeUnknownCode: Str, frozenAfterFreeze: Bool, unfrozenAfterUnfreeze: Bool, trainableNames: Array[Str], loadValue: Array[Float64], loadedFrozen: Bool, loadExtraCode: Str, mergeCollisionCode: Str, mergedNames: Array[Str], mergedGamma: Array[Float64], mergedFrozen: Bool, gradientAlpha: Array[Float64], gradientBeta: Array[Float64], bindMissingCode: Str }
type InitFacts = { zeros: Array[Float64], ones: Array[Float64], zeroStreamUnchanged: Bool, randomStreamAdvanced: Bool, fanIn: Array[Float64], fanInDeterministic: Bool, glorot: Array[Float64], normal: Array[Float64], normalDeterministic: Bool, normalNonZero: Bool, fallback: Bool, invalidShapeCode: Str }
type ActivationFacts = { count: Int, stateless: Bool, identity: Array[Float64], relu: Array[Float64], sigmoid: Array[Float64], tanh: Array[Float64], silu: Array[Float64], gelu: Array[Float64], named: Bool }
type DropoutFacts = { evaluation: Array[Float64], evalStreamUnchanged: Bool, zeroRate: Array[Float64], zeroStreamUnchanged: Bool, training: Array[Float64], masked: Bool, changed: Bool, deterministic: Bool, streamAdvanced: Bool, validation: Array[Str] }
type LinearFacts = { rankTwo: Array[Float64], rankTwoShape: Array[Int], rankOne: Array[Float64], rankOneShape: Array[Int], biasless: Array[Float64], biaslessShape: Array[Int], biaslessHasBias: Bool, parameters: Int, deterministic: Bool, streamAdvanced: Bool, validation: Array[Str], mismatchCode: Str }
type EmbeddingFacts = { gathered: Array[Float64], gatheredShape: Array[Int], rankedShape: Array[Int], ranked: Array[Float64], nonIntegerCode: Str, outOfBoundsCode: Str, validation: Array[Str] }
type PatchesFacts = { extentFlat: Int, extentStride: Int, invalidParamCode: Str, negativePadCode: Str, tooSmallCode: Str, spatial: Array[Int], mask: Array[Float64], indices: Array[Int], positions: Int, span: Int, channels: Int, inputCount: Int, rankCode: Str, listCode: Str, paddingCode: Str }
type ConvFacts = { oneD: Array[Float64], oneDShape: Array[Int], padded: Array[Float64], paddedShape: Array[Int], biasless: Array[Float64], twoD: Array[Float64], threeD: Array[Float64], threeDShape: Array[Int], inputGrad: Array[Float64], weightGrad: Array[Float64], biasGrad: Array[Float64], errors: Array[Str] }
type PoolFacts = { maxOneD: Array[Float64], avgOneD: Array[Float64], oneDShape: Array[Int], tieGrad: Array[Float64], allPaddedMaxCode: Str, allPaddedAvgCode: Str, maxTwoD: Array[Float64], avgTwoD: Array[Float64], maxThreeD: Array[Float64], avgThreeD: Array[Float64], threeDShape: Array[Int] }
type NormFacts = { layerAffine: Array[Float64], layerShape: Array[Int], rms: Array[Float64], groupAffine: Array[Float64], groupShape: Array[Int], batchTrain: Array[Float64], batchShape: Array[Int], updateNames: Array[Str], committedMean: Array[Float64], committedVar: Array[Float64], committedFrozen: Bool, batchEval: Array[Float64], validation: Array[Str], mismatchCode: Str, emptyCode: Str }
type ComposeFacts = { sequential: Array[Float64], sequentialShape: Array[Int], sequentialNames: Array[Str], sequentialParams: Int, residual: Array[Float64], residualShape: Array[Int], residualMismatchCode: Str, emptyCode: Str, duplicateCode: Str, prefixedNames: Array[Str], prefixedFrozen: Bool, prefixedCollisionCode: Str, identityValues: Array[Float64], identityParams: Int, freezeCycle: Bool, freezeUnknownCode: Str }
type AttentionFacts = { identity: Array[Float64], identityShape: Array[Int], identityParams: Int, expectedNames: Bool, blockValues: Array[Float64], blockShape: Array[Int], blockFinite: Bool, blockParams: Bool, validation: Array[Str], shapeCodes: Array[Str] }
type RecurrentFacts = { lstm: Array[Float64], lstmShape: Array[Int], gru: Array[Float64], gruShape: Array[Int], lstmParams: Int, gruParams: Int, lstmNames: Bool, gruNames: Bool, validation: Array[Str], forwardCodes: Array[Str] }
type LossFacts = { mse: Float64, mae: Float64, huber: Float64, mseGrad: Array[Float64], huberInvalidCode: Str, ceSoft: Float64, ceIndices: Float64, bce: Float64, kl: Float64, classificationCodes: Array[Str], ctcSingle: Float64, ctcTwo: Float64, ctcRepeated: Float64, ctcCodes: Array[Str], triplet: Float64, contrastive: Float64, contrastiveZero: Float64, metricCodes: Array[Str] }

fn main() -> Int
```

### Governance

- Store checks cover insert, upsert, replace shape refusal, freeze and unfreeze of unknown names, `load`, `merge`, `bind`, `gradientsOf`, `varOf`, and `trainable`; error codes are `AI0102` for invalid names and `AI0101` for shape mismatches.
- Initialization checks assert zero and one tensors, deterministic replay, untouched streams for constant schemes, bounds `±1/sqrt(fanIn)` and `±sqrt(6/(fanIn+fanOut))`, standard normal finiteness, and non-positive fan fallback.
- Layer checks hand-compute dense rank-one and rank-two outputs, biasless output, embedding gathers and index refusal (`AI0102`, `AI0103`), convolution outputs and gradients through gather/matmul, pooling values with padded divisor exclusion, and all-padded refusal (`AI0102`).
- Normalization checks follow the recorded variance-and-epsilon formulas for layer, RMS, group, and batch norms; batch running buffer updates use `0.1` momentum and are committed frozen through `Kit.commit`.
- Composition checks prove sibling prefix restoration, residual addition and shape refusal, duplicate and empty child refusal, frozen-prefix preservation, and module freeze lifecycle.
- Attention identity weights reproduce the input; block forward keeps shape with finite values; recurrent LSTM and GRU fixtures reproduce hand-computed hidden states at two timesteps and expose all gate parameter names.
- Loss checks pin regression, soft and index cross-entropy, binary cross-entropy, KL divergence, CTC, triplet, and smoothed contrastive values, plus their shape and argument error codes.

### Linkage

- **Requires:** [[src/Kit/Nn/State/Store|Store]], [[src/Kit/Nn/Init/Schemes|Schemes]], [[src/Kit/Nn/Layers/Activation|Activation]], [[src/Kit/Nn/Layers/Dropout|Dropout]], [[src/Kit/Nn/Layers/Linear|Linear]], [[src/Kit/Nn/Layers/Embedding|Embedding]], [[src/Kit/Nn/Layers/Patches|Patches]], [[src/Kit/Nn/Layers/Conv|Conv]], [[src/Kit/Nn/Layers/Pool|Pool]], [[src/Kit/Nn/Layers/Norm|Norm]], [[src/Kit/Nn/Modules/Module|Kit]], [[src/Kit/Nn/Modules/Compose|Compose]], [[src/Kit/Nn/Attention/Attention|Attention]], [[src/Kit/Nn/Recurrent/Recurrent|Recurrent]], [[src/Kit/Nn/Losses/Regression|Regression]], [[src/Kit/Nn/Losses/Classification|Classification]], [[src/Kit/Nn/Losses/Sequence|Sequence]], [[src/Kit/Nn/Losses/Metric|Metric]], [[src/Kit/Autograd/Graph/Tape|Tape]], [[src/Kit/Autograd/Engine/Backward|Backward]], [[src/Kit/Core/Validation/Rules|Rules]].
- **Consumed by:** `pudu test test`.

## Algorithm

1. Builders assemble fact records by constructing modules with seeded streams, replacing assembled parameters with fixed tensors through `Store.replace`, binding the store, and running `Kit.forward` or `Kit.evaluate`.
2. Each fact record is checked by a matching schema of named `Rules.check` entries with hand-derived constants or tolerance comparisons.
3. Error fields carry stable `KitError` codes from refused operations; validation results map through `Rules.failures` or failure codes.
4. `main` runs the fact suites through `Test.suite`, writes any failure details, and reports through `Test.report`.

## Negative Logic (Prohibited Paths)

- Do NOT rely on default random weights for formula checks; replace them with explicit values.
- Do NOT check only that forward returns `Ok` when a numeric value is the contract.
- Do NOT hide a refusal by unwrapping a failing result into a passing value; refused facts assert their stable error code.
- Do NOT use a random seed without replaying it to prove determinism.

## Edge Cases

- Empty spatial extents fail during mean reduction with `AI0102`, not as NaN arithmetic.
- Dropout evaluation and zero rate leave both values and stream unchanged.
- Padding in pooling never enters the average divisor and all-padded windows are refused.
- Batch norm evaluation reads committed frozen running buffers rather than batch statistics.
- Attention rejects non-divisible head counts and invalid dropout before building modules.
- CTC repeated labels require the blank between them; insufficient steps are refused.

## Depth

DEPTH DEEP. The suite spans every exported module in `Kit.Nn` across all seven tiers and checks numeric values, state lifecycle, gradients, and error codes.

## Grill Log

- **Q:** Why replace assembled parameters instead of reproducing the seeded initialization draws? **A:** Formula tests then isolate forward behavior from stream arithmetic, while dedicated initialization facts test the schemes themselves. _Rationale:_ a failure points at the layer or at the scheme, not both. _Rejected:_ relying on remembered seeded weights. **RESOLVED**
- **Q:** Why assert stable error codes rather than message text alone? **A:** Error codes are the boundary contract callers match on; message wording can improve without breaking callers. _Rationale:_ code equality checks the documented category. _Rejected:_ only checking that a call returned `Err`. **RESOLVED**

## Variants

- Rejected: one monolithic fact record for every tier; separate records let a failing family report through its own schema and keep rules readable.

## Referenced by

[[test/Kit/_MOC|Test]] · [[src/Kit/Nn/_MOC|Nn]] · [[subsystems/Qualification]]
