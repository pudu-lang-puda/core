---
type: module
path: "@root/src/Kit/Nn/Layers/Norm.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, layers, norm]
aliases: [Norm, Kit.Nn.Layers.Norm]
---

# Norm

> `@Kit.Nn.Layers.Norm`: layer, RMS, group, and batch normalization built from recorded operations.

## Purpose

Builds normalization modules over recorded autograd operations. Layer norm and RMS norm normalize the last axis; group norm normalizes groups of channels and their spatial extents; batch norm normalizes each channel across batch and spatial extents and maintains running mean and variance buffers updated through pass updates during training. Stability uses the epsilon shift and a recorded `-0.5` power for the inverse root; no new op is required.

## Interface

### Signatures

```pudu
export fn layerNorm(name: Str, features: Int, epsilon: Float64, dtype: DType) -> Fallible[Module]
export fn rmsNorm(name: Str, features: Int, epsilon: Float64, dtype: DType) -> Fallible[Module]
export fn groupNorm(name: Str, groups: Int, channels: Int, epsilon: Float64, dtype: DType) -> Fallible[Module]
export fn batchNorm(name: Str, channels: Int, momentum: Float64, epsilon: Float64, dtype: DType) -> Fallible[Module]
```

### Governance

- `features` and `channels` must be positive; dtype must be floating; `epsilon` must be positive and finite; `momentum` must lie in `[0, 1]`; `groups` must be positive and divide `channels` (`InvalidArgument` otherwise).
- Layer norm parameters are `weight` ones `[features]` and `bias` zeros `[features]`; input last extent must equal `features` (`ShapeMismatch`).
- RMS norm has only `weight` ones `[features]`; input last extent must equal `features`.
- Group norm has `weight` ones `[channels]` and `bias` zeros `[channels]`; input shape must be `[N, C, *spatial]` with `C == channels`.
- Batch norm has `weight` ones `[channels]`, `bias` zeros `[channels]`, and frozen buffers `running_mean` zeros `[channels]` and `running_var` ones `[channels]`.
- Batch norm training normalizes with batch statistics and emits updates for both running buffers computed as `(1 - momentum) * running + momentum * batch`; eval normalizes with the bound running buffers and emits no updates.
- All inverse roots are recorded powers with exponent `-0.5` after adding epsilon; variance is the biased mean of squared deviations (or of squares for RMS).
- Batch norm normalizes with the biased variance. The running variance is updated with the unbiased batch variance, the biased value times `n / (n - 1)` where `n` counts the values per channel (batch and spatial extents together). With one value per channel the factor is taken as one, so the update stays finite. This matches `BatchNormOps.batchNormUpdateStats`.

### Linkage

- **Requires:** [[Store]], [[Kit]], [[Tape]], [[Var]], [[Arith]], [[Structure]], [[Create]], [[Tensor]], [[Shape]], [[Error]].
- **Consumed by:** [[Attention]] (transformer block), tests.

## Algorithm

1. Constructors validate parameters and build stores with ones/zeros tensors; batch norm inserts and freezes the two buffers.
2. **Layer norm:** reshape-free last-axis mean (kept), subtract, square, last-axis mean, shift epsilon, power `-0.5`, multiply centered by inverse root, multiply by weight, add bias.
3. **RMS norm:** square, last-axis mean, shift epsilon, power `-0.5`, multiply input by inverse root, multiply by weight.
4. **Group norm:** reshape `[N, groups, (channels / groups) * spatial]`, apply last-axis normalization without affine terms, reshape back, multiply by weight and add bias broadcast through reshaped `[1, channels, 1, ...]` parameters.
5. **Batch norm:** reshape to `[N, C, spatial]`, permute to `[C, N, spatial]`, reshape `[C, N * spatial]`, compute per-channel mean and variance with kept axis, normalize, reshape and permute back, apply weight and bias broadcast as `[C, 1]`. Training reads batch mean and variance values, computes updated running buffers on host arrays (running variance from the unbiased batch variance), and appends `Update` entries named by the pass prefix; eval reshapes the bound running buffers and uses them for mean and variance.

## Negative Logic (Prohibited Paths)

- Do NOT add epsilon after the inverse root; it belongs inside the variance before the power.
- Do NOT let batch buffers stay trainable; constructors freeze them and `Kit.commit` keeps them frozen.
- Do NOT update running buffers during evaluation.
- Do NOT normalize over a wrong axis or skip shape validation.
- Do NOT call raw tensor kernels for normalization; gradients must come from recorded ops.

## Edge Cases

- Empty spatial or normalized extents fail in the recorded mean reduction with `InvalidArgument` (`AI0102`), so normalization never produces NaN from a zero division; callers keep batch and normalized axes non-empty.
- `momentum` zero keeps running buffers unchanged while still emitting updates; `momentum` one replaces them with the batch statistics.
- Input rank two for batch norm has spatial extent one; batch norm requires rank at least two.
- Group norm with `groups == channels` is instance normalization per channel; `groups == 1` is layer norm over channels and space without bias.

## Depth

DEPTH DEEP. Axis permutation, broadcast affine reshaping, running-buffer updates, and validation live here across four normalization kinds. Deletion test: each variant would repeat normalize-axis arithmetic and buffer commit naming.

## Grill Log

- **Q:** Why compute the inverse root via a recorded power? **A:** Power with exponent `-0.5` already has a backward rule, and the rule is itself recorded. _Rationale:_ no square-root op is needed and higher-order gradients remain available. _Rejected:_ adding a square-root op and rule. **RESOLVED**
- **Q:** Why normalize with the biased variance but store the unbiased variance in `running_var`? **A:** Normalization must divide by the element count so each output has the exact batch variance, while the running buffer estimates the variance of the population the batch came from, which needs the `n / (n - 1)` correction. _Rationale:_ the two uses have different targets. _Rejected:_ one biased variance for both, which underestimates the population variance for small batches. **RESOLVED**
- **Q:** Why emit buffer updates through the pass instead of mutating the store during forward? **A:** Forward passes return a new pass; commit is separated so callers can choose whether to persist updates. _Rationale:_ evaluation and dry runs never mutate state. _Rejected:_ mutating a bound store inside a layer step. **RESOLVED**

## Variants

- Rejected: separate normalization modules per kind with duplicated normalize helpers; one module shares axis math and affine broadcasting.

## Referenced by

[[Attention]] · [[Kit.NnTest]] · [[test/Kit/TrainingSemanticsTest]]
