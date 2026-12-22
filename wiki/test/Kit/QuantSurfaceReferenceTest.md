---
type: test
path: "@root/test/Kit/QuantSurfaceReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, quantization, pooling, reference]
---

# QuantSurfaceReferenceTest

Qualification suite for quantized codes, quantization observers, parameter search, and quantized pools and normalizations. The file holds one suite, `QuantSurfaceReference`, with one test case, "quantized codes answer independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by operation.

| Record | Covers |
| ------ | ------ |
| `quantizePerTensor clamps infinities` | Codes of negative infinity, positive infinity, and a large finite value, which take the two ends of the code range. |
| `quantizePerTensorDynamic` and `dynamic scale` | The codes and the scale chosen from the data's range. |
| `quantizedMaxPool1d`, `quantizedMaxPool2d`, `quantizedMaxPool3d` | Pooling over the codes with strides, paddings, and windows that reach past the edge. |
| `quantizedBatchNorm` | Normalization of quantized codes against the output scale and zero point. |
| `fusedMovingAvgObsFakeQuant` | The observed range update and the simulated quantized values. |
| `chooseQparamsOptimized` | The scale and zero point chosen by the parameter search. |
| `per channel scales`, `per channel zero points` | The parameters kept for each channel. |
| `emptyQuantized` | An empty quantized tensor of a given shape. |

## Refusals

`refusals` runs six calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| Codes for a value that is not a number | Refused. |
| Codes with a zero point outside the codes | Refused. |
| A simulated quantization with a zero point outside the codes | Refused. |
| A pool with a window wider than its input | Refused. |
| A pool whose padding alone is above half its window | Refused. |
| Codes of a float dtype | Refused. |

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

- The suite reaches the operations through [[src/Kit/Tensor/Ops/QuantSurface]].
- Not covered: the quantization of dtypes outside the four integer codes.

## Grill Log

- **Q:** Why do infinities clamp to the end codes instead of being refused?
  **A:** An infinity is a value beyond every code, and the nearest code is its correct quantized value. Clamping before the integer conversion keeps the conversion from receiving a value it cannot hold. _Rationale:_ the answer is the saturated code, which is the defined result. _Rejected:_ refusing infinities, which would reject a legitimate saturated input. **RESOLVED**
- **Q:** Why is NaN refused while infinities clamp?
  **A:** A NaN has no nearest code, so no code can stand for it. An infinity has an obvious nearest code. _Rationale:_ a refusal is the only honest answer for a value with no code. _Rejected:_ mapping NaN to a fixed code, which would hide the bad input. **RESOLVED**
- **Q:** Why is a zero point outside the codes refused?
  **A:** Zero must be exactly representable, and a zero point outside the codes cannot be a code. _Rationale:_ an out-of-range zero point would make zero unrepresentable. _Rejected:_ clamping the zero point, which would change every quantized value. **RESOLVED**
- **Q:** Which pool parameters are refused?
  **A:** A kernel or stride below one, negative padding, a window wider than the padded input, and padding above half the window. The refusal names the window and padding rule. **RESOLVED**
- **Q:** Do the 1D, 2D, and 3D pools share one implementation?
  **A:** Yes. Each one forwards its window, stride, and padding to one shared function over the codes, which takes one entry for each spatial axis. _Rationale:_ one set of refusals and one maximum over the codes. _Rejected:_ three copies of the same loop. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/QuantSurface]]
