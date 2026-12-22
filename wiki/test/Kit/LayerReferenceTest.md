---
type: test
path: "@root/test/Kit/LayerReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, layers, activations, convolution, padding, reference]
---

# LayerReferenceTest

Qualification suite for the neural-network layer functions: activations, convolutions, resampling, sampling grids, and padding. The file holds one suite, `LayerReference`, with one test case, "layers answer independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by family.

| Group | Covers |
| ----- | ------ |
| `activations` | Elementwise activations and their variants: `elu`, `celu`, `selu`, `hardtanh`, `hardsigmoid`, `hardswish`, `softplus`, `mish`, `logsigmoid` at ordinary and far inputs, `softsign`, `hardshrink`, `softshrink`, `tanhshrink`, `softmin`, `prelu`, `threshold`, and `rrelu` without training. |
| `distances and normalization` | `pairwiseDistance`, and `localResponseNorm` on an even and an odd window. |
| `convolutions` | `conv1d`, `conv2d`, `conv3d`, the general `convolution`, `convTranspose3d`, `convTbc`, and `unfold`. |
| `resampling` | Nearest and bilinear upsampling, `interpolate` in both modes, `upsample`, `affineGrid`, `gridSample`, and `gridSampler3d`. |
| `padding` | Constant, reflection, replication, and circular padding in one, two, and three dimensions, and `zeroPad2d`. |

## Refusals

`refusals` runs four calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| A reflection padding wider than its input | Refused. |
| A convolution kernel larger than its input | Refused. |
| An interpolation with an unknown mode, `cubic` | Refused. |
| A convolution with a stride of zero | Refused. |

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

- The suite reaches the operations through the layer modules [[src/Kit/Nn/Layers/Functional]], [[src/Kit/Nn/Layers/FunctionalExt]], [[src/Kit/Nn/Layers/FunctionalFinal]], [[src/Kit/Nn/Layers/FunctionalSurface]], [[src/Kit/Nn/Layers/ConvExt]], [[src/Kit/Nn/Layers/PadOps]], [[src/Kit/Nn/Layers/Volumetric3d]], and [[src/Kit/Nn/Layers/Compat]].
- Not covered: every layer in the unit. The suite checks the groups listed above.

## Grill Log

- **Q:** Why is the tolerance relative to the largest reference value of each record?
  **A:** A sum of products carries an error that scales with the largest term, not with each value. A value near zero in a record of large values would otherwise demand an impossible precision. _Rationale:_ the tolerance matches the arithmetic error the operations carry. _Rejected:_ a fixed absolute tolerance, which fails on large-valued records. **RESOLVED**
- **Q:** How is a refused call told apart from a wrong answer?
  **A:** A refused call is an error and is checked in the refusals rule. A call that answers is a record, and its values are checked in the mismatches rule. _Rationale:_ a refusal is a correct answer for an out-of-domain call, and it must not be counted as a mismatch. _Rejected:_ comparing the error message. **RESOLVED**
- **Q:** Why is a NaN expected value matched only by a NaN?
  **A:** NaN compares false to everything, so an ordinary equality would never agree with it. _Rationale:_ a NaN reference must be answered by a NaN. _Rejected:_ treating NaN as always mismatched. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Layers/FunctionalExt]]
- [[src/Kit/Nn/Layers/PadOps]]
- [[src/Kit/Nn/Layers/ConvExt]]
