---
type: test
path: "@root/test/Kit/ShapeReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, shape, reference, construction]
---

# ShapeReferenceTest

Qualification suite for the shapes, indices, layouts, and constructed values of the tensor unit. The file holds one suite, `ShapeReference`, with one test case, "shapes and values follow independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by the kind of operation they check.

| Group | Covers |
| ----- | ------ |
| `joins` | Joining and splitting: `vstack`, `hstack`, `dstack`, `rowStack`, `tensorSplit` with uneven parts, `vsplit`, `dsplit`, `broadcastTensors`, `diagflat` (above and below the diagonal), `tile` with fewer and more axes, `ravel`, `concatenate`, and `indexAdd`. |
| `indexed` | Gathering, scattering, and masking: `maskedSelect`, `gather`, `scatter`, `takeAlongDim`, `selectScatter`, `sliceScatter`, `asStrided`, `indexCopy`, `unravelIndex`, `put`, `indexFill`, `take`, `nonzero`, `isin`, `sliceInverse`, and `indexReduce`. |
| `layouts` | Views and copies that change only the shape or the layout: `flattenRange`, `unflatten`, `moveaxis`, `swapaxes`, `narrow`, `unbind`, `flip`, `permute`, `expandAs`, `broadcastShapes`, `atleast1d` to `atleast3d`, `adjoint`, the `*Copy` family (`viewCopy`, `permuteCopy`, `sliceCopy`, `splitCopy`, and others), `resize`, and `set`. |
| `summaries` | Constructed and reduced values: `trilIndices` and `triuIndices` (rows and columns), `eyeRect`, `zerosLike`, `onesLike`, `arange` (downwards, away from its end, and in tenths), `range` (including its end), `argsort`, `unique`, `kthvalue`, the `nan*` reductions, `stdMean`, `anyAll`, `allAll`, `histc`, `histogramdd`, `gradient` of a matrix, `argmin`, `sumTo`, the saturating integer casts, and `toBool`. |

## Refusals

`refusals` runs eleven calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| A gather past the axis length | Refused. |
| A take past the end | Refused. |
| A put past the end | Refused. |
| An unflatten to another element count | Refused. |
| A narrow past the end | Refused. |
| Broadcasting shapes that do not broadcast | Refused. |
| A strided view past the storage | Refused. |
| An index copy past the end | Refused. |
| A flat index past the element count | Refused. |
| An `arange` with a zero step | Refused. |
| An `arange` with an undefined end | Refused. |

## Tolerance

A value agrees when it equals the expected value, or when `|found - expected| <= 1e-12 * |expected| + 1e-20`. The absolute term of `1e-20` covers values that are zero or very small. NaN agrees with NaN only. The shape must match exactly.

## Rules

The rules are built by `Rules.schema` over the `ReferenceFacts` record, which holds two lists of lines.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `mismatches` | `mismatches` | Every call answers its reference values and shape. |
| `refusals` | `refusals` | Every call outside the domain of its operation is refused. |

## Diagnostic

Each mismatch, and each refusal that was answered, is written to the error stream as one line that names the call, the answer found, and the expected answer. A call whose record itself failed reports the failure message in place of the answer.

## Scope

- The suite reaches the operations through the tensor unit's tiers: Compose, Layout, Construct, and Ops.
- The `arange` records and refusals check the construction rules of [[src/Kit/Tensor/Construct/Create]].
- Not covered: the sparse layouts, which are checked in [[test/Kit/LinearReferenceTest]], and the elementwise functions, which are checked in [[test/Kit/PointwiseReferenceTest]].

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Construct/Create]]
- [[src/Kit/Tensor/Ops/Indexing]]
- [[src/Kit/Tensor/Layout/View]]
