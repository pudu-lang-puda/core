---
type: test
path: "@root/test/Kit/SurfaceReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, layout, copies, sobol, spectra, reference]
---

# SurfaceReferenceTest

Qualification suite for layouts, copies, low-discrepancy points, and spectra. The file holds one suite, `SurfaceReference`, with one test case, "layouts, copies, and points answer independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

| Record | Covers |
| ------ | ------ |
| `sobolDraw` | Seven points of the Sobol sequence in sixteen dimensions, shape `[7, 16]`. The first point lies at one half in every dimension, and the later points follow the Gray-code order. |
| `emptyStrided`, `emptyPermuted`, `order of permuted axes` | Strided and permuted empty tensors and the order their axes answer in. |
| `indices of the filled entries` | The positions of the filled entries of a tensor. |
| `conjPhysical`, `squeezeCopy`, `unsqueezeCopy`, `viewAsRealCopy` | Copies of conjugate, squeezed, unsqueezed, and real-view tensors. |
| `map of two tensors`, `embeddingRenorm`, `indexPut`, `vmap` | Elementwise maps over two tensors, embedding renormalization, indexed assignment, and the vectorized map. |
| `fromBuffer` | A tensor read from a byte buffer. |
| `melFilterbank`, `istft` | A mel filterbank and the inverse short-time transform. |

## Refusals

`refusals` runs six calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| An empty strided tensor with a stride below zero | Refused. |
| An empty permuted tensor whose axis is named twice | Refused. |
| Sobol points in seventeen dimensions, which exceed the direction numbers | Refused. |
| A buffer read that ends before its element count | Refused. |
| A file read whose file is absent | Refused. |
| An index put at a coordinate past the edge | Refused. |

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

- The suite reaches the operations through [[src/Kit/Tensor/Ops/TensorMeta]], [[src/Kit/Tensor/Ops/CopyViews]], [[src/Kit/Tensor/Layout/View]], [[src/Kit/Tensor/Ops/Signal]], [[src/Kit/Tensor/Ops/Spectral3d]], [[src/Kit/Tensor/Ops/FinalCompat]], and [[src/Kit/Tensor/Ops/LinalgComplete]].
- The Sobol record checks the engine that [[src/Kit/Random/Sources/LowDiscrepancy]] supplies the directions to.

## Grill Log

- **Q:** Why is the first Sobol point checked at one half in every dimension?
  **A:** The first drawn point has Gray code one, so it takes only the first direction of each dimension. The first direction is the top bit, which is one half. _Rationale:_ a value that follows from the construction, checked by hand. _Rejected:_ checking only the shape. **RESOLVED**
- **Q:** Why is the Sobol refusal at seventeen dimensions and not at sixteen?
  **A:** Sixteen is the largest dimension with a direction table, so it is valid. Seventeen is the first dimension that has no table. _Rationale:_ the test sits at the edge of the valid range. _Rejected:_ a large arbitrary dimension, which would not test the boundary. **RESOLVED**
- **Q:** Why does a missing file count as a refusal?
  **A:** The read is refused, so the call answers an error and no tensor. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Random/Sources/LowDiscrepancy]]
- [[src/Kit/Tensor/Ops/TensorMeta]]
