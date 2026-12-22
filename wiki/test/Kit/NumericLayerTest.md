---
type: test
path: "@root/test/Kit/NumericLayerTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, numeric, undefined, quantization, reference]
---

# NumericLayerTest

Qualification suite for the numeric layer: loss, log-probability, and recurrent results, fractional and quantized forms, layout conversions, and undefined values that must stay visible through norms, pools, losses, and deviations. The file holds one suite, `NumericLayer`, with one test. The test passes when a `Rules` schema accepts the collected facts: no claim is broken, and every refusal is made by name.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. Reference values are written in the test as plain numbers, computed by a separate program.

A value matches when its difference from the reference is at most `1e-12 * (1 + |expected|)`. A tensor matches when its length and every value match. An undefined claim holds when the result is NaN.

Undefined elements are placed in the inputs of the undefined-value claims. Each such input holds one NaN at a position that is neither first nor largest, so a result that drops the element by reading only the first or largest value fails.

A refusal is checked by its message. The call must fail, and its message must contain the setting or element that was refused. A call that is answered instead is listed as `accepted:` with its name.

## Claims

One row for each `Claim` built in `losses()`, `layers()`, and `hidden()`.

### Losses and log-probabilities (`losses()`)

| Claim | Checks |
| ----- | ------ |
| the adaptive loss | `adaptiveLogSoftmaxWithLoss` equals its reference value |
| the fused linear loss | `linearCrossEntropy` equals its reference value |
| the smoothed linear loss | `linearCrossEntropyLoss` with label smoothing `0.2` and ignore index `-100` equals its reference value |
| the linear loss with an ignored row | The same loss with no smoothing and one ignored row equals its reference value |
| endless low logits before the target | A target after two endless low logits gives `ln 2` |
| log-probabilities | `Sampler.logProbs` on five logits equals its reference |
| a summed exponential of an empty span | `logSumExp` over an empty span gives negative infinity |
| a summed exponential of endless low values | `logSumExp` over two negative infinities gives negative infinity |

### Layers (`layers()`)

| Claim | Checks |
| ----- | ------ |
| a quantized tanh cell | `quantizedRnnTanhCell` equals its reference state |
| a quantized rectified cell | `quantizedRnnReluCell` equals its reference state |
| a quantized gated cell | `quantizedLstmCell` hidden and cell values equal their references |
| a fractional pool | `fractionalMaxPool2d` over a row of ten values equals its reference |
| a fractional pool down the rows | `fractionalMaxPool2d` over a column of ten values equals its reference |
| a volume pooled to two | `fractionalMaxPool3d` gives its reference values |
| a scaled product added | `scaledAddmm` equals its reference |
| a grouped product | `groupedMm` equals its reference |
| a scaled grouped product | `scaledGroupedMm` equals its reference |
| a kernel with channels last | The 2-D weight memory-format conversion equals its reference layout |
| a kernel turned back | Converting the 2-D weight back returns the input |
| a deep kernel with channels last | The 3-D weight memory-format conversion equals its reference layout |
| a deep kernel turned back | Converting the 3-D weight back returns the input |
| codes at a dynamic scale | `quantizeTensor` with a dynamic scale gives the reference codes |
| the dynamic scale | The dynamic scale equals `0.01` |
| codes at a first scale | `quantizeTensorDual` gives the reference coarse codes |
| codes at a second scale | `quantizeTensorDual` gives the reference fine codes |

### Undefined values (`hidden()`)

Each claim is named "an undefined value in" its subject.

| Subject | Claims |
| ------- | ------ |
| losses | log-softmax, log-probabilities, the adaptive loss, the fused linear loss, the divergence with an undefined target, a triplet loss |
| norms and distances | the sum norm, the length, the largest norm, the column norm, the row norm, the vector length, the cubic norm, the endless vector norm, the distance, the cubic distance, pairwise distances, norms along an axis, the deviation, the total norm |
| pools | a pooled line, a line pooled by powers, a pooled plane, a plane pooled by powers, a fractional pool, a pooled volume, a fractional volume |

## Refusals

`accepted()` runs each call below. Each call must be refused, and its message must name the setting or element shown.

| Call | Named in message |
| ---- | ---------------- |
| `quantizeTensor` with an undefined element | `finite` |
| `quantizeTensor` with zero point `128` | `zeroPoint` |
| `quantizeTensor` with row-wise scales | `tensor-wise` |
| `quantizeTensor` with block-wise scales | `tensor-wise` |
| `quantizeTensor` with a swizzled layout | `swizzled` |
| `quantize` (Nf4) with an endless weight | `finite` |
| `clipGradNorm` with an undefined gradient | `finite` |
| `quantize` (Nf4) with an undefined weight | `finite` |

## Scope

- `sqrt`, `power`, `larger`, and `logSumExp` are in [[src/Kit/Core/Numeric/Elementary]].
- Fused, adaptive, and smoothed losses, the fractional pool, and the KL divergence are in [[src/Kit/Nn/Layers/FunctionalFinal]], [[src/Kit/Nn/Layers/FunctionalSurface]], and [[src/Kit/Nn/Layers/Compat]].
- Pooling, norms, and deviations of the layer and tensor units are in [[src/Kit/Nn/Layers/ConvExt]], [[src/Kit/Nn/Layers/GridAndPool]], [[src/Kit/Nn/Layers/FunctionalExt]], [[src/Kit/Tensor/Ops/Access]], and [[src/Kit/Tensor/Ops/LinalgExt]].
- Quantized recurrent cells are in [[src/Kit/Nn/Recurrent/RnnSurface]].
- Quantizers are in [[src/Kit/Quantization/Engine/Codec]], and the log-probabilities are in [[src/Kit/Inference/Sampling/Sampler]].

## Grill Log

- **Q:** Why are undefined elements placed at one position of an ordinary input?
  **A:** A position shows which outputs depend on it, and an ordinary input shows that the other outputs are unchanged. The result is then read at every dependent output. _Rejected:_ a whole input of undefined values, which cannot separate a fault from a dependency. **RESOLVED**
- **Q:** Why is the undefined element neither first nor largest?
  **A:** A result that reads only the first or the largest element would never see the undefined value, so it could pass with a finite answer. A middle position forces the result to read it. **RESOLVED**
- **Q:** Why must an undefined value win a maximum and survive a root or a power?
  **A:** A number in its place hides a broken computation. The claim reads the maxima and the roots and powers that every norm and pool uses, so one fault in the scope shows in each result that reads it. **RESOLVED**
- **Q:** Why are the refusals checked by name?
  **A:** A refusal for the wrong setting would pass a check on the call alone. The message must name the setting, so each refusal is tied to the value that caused it. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
