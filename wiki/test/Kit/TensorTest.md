---
type: module
path: "@root/test/Kit/TensorTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_score: 0.62
depth_status: DEEP
coupling: 9.0
interface_stability: 0.85
tags: [module, test, qualification, tensor, dispatch]
aliases: [TensorTest, Kit.TensorTest]
---

# TensorTest

> /** @Test.Tensor.Suite: views share storage, broadcasting and reductions agree with hand-computed results, both matmul paths agree, and dispatch refuses what no backend runs */

## Purpose

The tensor suite. It checks view semantics (transposes, slices, selections, expansions, reshapes), arithmetic and reductions, matrix products on both kernel paths, joins and splits, and the default runtime's dispatch and refusal. Every group is a fact record checked by a `Rules.schema`, so each failure names its rule code.

## Interface

### Signatures

```pudu
module Kit.TensorTest

type ViewFacts = { transposed: Array[Float64], contiguous: Bool, sliced: Array[Float64], selected: Array[Float64], expanded: Array[Float64], reshaped: Array[Int], element: Float64, refusedReshape: Bool }

type MathFacts = { added: Array[Float64], addedShape: Array[Int], strided: Array[Float64], relu: Array[Float64], less: Array[Float64], rowSums: Array[Float64], columnMax: Array[Float64], mean: Float64, argmax: Array[Float64], rounded: Float64, chosen: Array[Float64] }

type ProductFacts = { square: Array[Float64], wide: Array[Float64], batched: Array[Float64], batchedShape: Array[Int], vector: Array[Float64], mismatch: Bool, rowsNan: Bool, dotsNan: Bool, softmax: Array[Float64], softmaxSum: Float64, logSoftmax: Float64 }

type JoinFacts = { joined: Array[Float64], joinedShape: Array[Int], stacked: Array[Int], pieces: Int, second: Array[Float64], padded: Array[Float64], rows: Array[Float64] }

type DispatchFacts = { product: Array[Float64], backends: Int, refused: Bool, workerCodes: Array[Str], workersRefused: Str, workersAccepted: Bool }

fn main() -> Int
```

Private helpers: `allNear`, `tensor`, `valuesOf`, `shapeOf`, `matrix`, and the fact builders and schemas for each group.

### Governance

- Expected values are hand-computed in the rule text. The matrix product of `[[1, 2], [3, 4]]` and `[[5, 6], [7, 8]]` must give `[19, 22, 43, 50]`; the wide path must give its outer-product values.
- Softmax and log-softmax of `[1, 2, 3]` are compared to reference values within `1e-15`.
- Dispatch checks go through the default runtime from the entry unit and the options unit; they do not build their own backend.

### Linkage

- **Requires:** [[src/Kit|Ai entry]] (`runtime`, `capabilities`), [[src/Kit/Compute/Dispatch/Runtime|Runtime]], [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] (`create`), [[src/Kit/Cpu/Config/Options|Options]] (`validateOptions`), [[src/Kit/Core/Errors/Error|Error]], [[src/Kit/Core/Validation/Rules|Rules]], and the tensor unit's construction, elementwise, linear algebra, reduction, join and view operations.
- **Consumed by:** test runner for the package.

## Algorithm

1. `matrix()` builds the 2 by 3 counting matrix; `tensor` builds float64 tensors from values and a shape.
2. View facts read through a transpose, a stepped slice, a negative selection, an expansion of an extent of one, a reshape with an inferred extent, a coordinate read, and a refused reshape.
3. Math facts check broadcast addition, a strided product, a rectifier, a comparison, sums and maxima along axes, a mean, argmax with ties, a float32 round, and a masked choice.
4. Product facts check the square and row (wide) paths, a batch against a matrix, a vector right operand, an inner-extent mismatch, softmax, and log-softmax. `rowsNan` and `dotsNan` multiply a zero factor by infinity on the row path and on the dot path; both must answer NaN.
5. Join facts check concatenation, stacking, a split into pieces of sizes one and two, padding, and row gathering.
6. Dispatch facts run the default runtime: a float64 product must route to the CPU backend; a complex64 product must be refused with `UnsupportedOperation`; `workerCodes` must hold exactly `AI0301` for zero workers; `workersRefused` must be `AI0102` for 100000 workers; `workersAccepted` must hold for 8 workers; the registry must hold one backend.
7. `main` registers one `Test.that` per schema and runs the suite; failures are written to the error stream and `Test.report` decides the result.

## Negative Logic (Prohibited Paths)

- Do NOT compute an expected value by running the code under test and copying the result.
- Do NOT accept a complex-dtype result from dispatch; refusal is the expectation.
- Do NOT replace the default runtime with a test-only backend in the dispatch group.
- Do NOT widen the softmax tolerance beyond `1e-15`.

## Edge Cases

- Helpers that receive a failed result return an empty array or a sentinel shape; the schema then fails on the expected value, so a broken operation cannot pass by returning empty data.
- A transposed view reports itself non-contiguous.
- Inner-extent mismatch in matrix product must return `Err`.
- A zero factor against infinity yields NaN on both kernel paths (`rowsNan`, `dotsNan`); a path that skipped zero factors would fail these rules.

## Depth

DEPTH 0.62 (DEEP). Five groups cover the tensor unit and the dispatch path from the entry unit. Removing it leaves view, kernel and dispatch behaviour unchecked.
Deletion test: the only written record of the hand-computed matrix and softmax results is here.

## Grill Log

- **Q:** Should the dispatch group use the default runtime or a custom one? **[RESOLVED]**
  **A:** The default runtime. The group then tests what consumers actually get. _Rejected:_ a test-only runtime (tests a configuration nobody ships).
- **Q:** What should a refused complex product expect? **[RESOLVED]**
  **A:** An `UnsupportedOperation` error. Refusal is the defined behaviour, not a skipped case. _Rejected:_ skipping the check until complex kernels exist (loses the refusal guarantee).
- **Q:** Should the two matmul paths be compared to each other or to reference values? **[RESOLVED]**
  **A:** Both, with hand-computed values. Agreement alone would pass if both paths shared a bug. _Rejected:_ comparing the paths only.
- **Q:** Should a helper return a default on failure? **[RESOLVED]**
  **A:** Yes, but the default is a value no correct operation produces, so the rule still fails. _Rejected:_ panicking in a helper (stops the suite and hides other failures).

## Variants

Rejected shapes:

- One group per operation: duplicates tensor construction and hides cross-operation regressions.
- Property-based generation of inputs: outside the current test toolchain; expectations are fixed instead.

## Referenced by

[[test/Kit/_MOC|Test]] · [[src/Kit/Compute/Dispatch/Runtime|Runtime]] · [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] · [[src/Kit|Ai entry]]
