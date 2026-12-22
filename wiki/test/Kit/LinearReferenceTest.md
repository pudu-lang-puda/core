---
type: test
path: "@root/test/Kit/LinearReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, linalg, transforms, sparse, quantization, reference]
---

# LinearReferenceTest

Qualification suite for the linear algebra, transforms, sparse products, and quantizers of the tensor unit. The file holds one suite, `LinearReference`, with one test case, "linear algebra answers independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. A record passes when the answered shape equals the expected shape and every value agrees.

A call that must be refused runs through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by family.

| Group | Covers |
| ----- | ------ |
| `products` | Matrix and vector products and their variants (`mm`, `mv`, `bmm`, `addmm`, `baddbmm`, `addbmm`, `inner`, `dot`, `ger`, `vdot`, `tensordot`, `multiDot`); the Einstein summations of [[src/Kit/Tensor/Ops/Einsum]], covering transposed answers, batches, a diagonal, a trace, three operands, summed free axes, an implied answer, a kept shared axis, and an outer product; factorizations and solves (`choleskySolve`, `logdet`, `solveEx`, `triangularSolve`, `luFactorEx`, `ldlFactorEx`, `geqrf`, `ormqr`); singular values (`svdvals` of tall and wide matrices, `svd` of a wide matrix, `svdLowrank`, `pcaLowrank`); eigenvalues (`eigvalsh`, `eig` and `eigvals` of a symmetric and of an unsymmetric matrix, `lobpcg`); and `gradient2d` and `histogramdd2d`. |
| `transforms` | Fourier transforms and their real and imaginary parts: `fftn`, `ifftn`, `rfftn`, `fft` of six points, `ihfft`, `ihfft2`, `ihfftn`, `irfftn`, `hfft`, `hfft2`, `hfftn`, `fft2Magnitude`, `angle`, `complexAngle`, `hammingWindow`, and `stft`. |
| `sparse` | Sparse products (`smm`, `dsmm`, `hsmm`, `hspmm`, `saddmm`, `sspaddmm`, `sampledAddmm`), sparse layout queries (`isSparse`, `denseDim`, `sparseDim`, `crowIndices`, `colIndices`, `checkSparseInvariants`), `sparseMask`, `spdiags` above and below the main diagonal, coalescing, and the conversions between coordinate and compressed forms. |
| `quantized` | Per-tensor and per-channel fake quantization with affine parameters, `quantizePerChannel`, and `quantizedMaxPool1d`. |

## Refusals

`refusals` runs nine calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| Eigenvalues of a rotation, which are not real | Refused with `UnsupportedOperation`. |
| An einsum letter with two extents | Refused with `ShapeMismatch`. |
| An einsum answer letter that occurs in no operand | Refused with `InvalidArgument`. |
| An einsum with an operand missing | Refused with `InvalidArgument`. |
| Eigenvalues that the step budget does not reach | Refused with `UnsupportedOperation`. |
| A product of unmatched extents | Refused. |
| A singular system solved exactly | Refused with `InvalidArgument`. |
| A sparse coordinate past the matrix | Refused. |
| A fake quantizer with a zero scale | Refused. |

## Tolerance

A value agrees when it equals the expected value, or when `|found - expected| <= 1e-12 * scale`. The scale is the largest magnitude among that record's reference values, and it is at least one. NaN agrees with NaN only. The shape must match exactly. The tolerance is therefore relative to the largest reference value of the record, which is the error that sums of products carry, and not to each value separately.

## Rules

The rules are built by `Rules.schema` over the `ReferenceFacts` record, which holds two lists of lines.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `mismatches` | `mismatches` | Every call answers its reference values and shape. |
| `refusals` | `refusals` | Every call outside the domain of its operation is refused. |

## Diagnostic

Each mismatch, and each refusal that was answered, is written to the error stream as one line that names the call, the answer found, and the expected answer. A call whose record itself failed reports the failure message in place of the answer.

## Scope

- The suite reaches the operations through [[src/Kit/Tensor/Ops/LinalgComplete]], [[src/Kit/Tensor/Ops/LinalgEx]], [[src/Kit/Tensor/Ops/Eigen]], [[src/Kit/Tensor/Ops/Einsum]], [[src/Kit/Tensor/Ops/SpectralExt]], [[src/Kit/Tensor/Ops/Signal]], and the sparse and quantization modules.
- The eigenvalue records and the refusals of the non-real case check [[src/Kit/Tensor/Ops/Eigen]] `realSchur`.
- Not covered: every decomposition in the unit. The suite checks the groups listed above.

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Einsum]]
- [[src/Kit/Tensor/Ops/Eigen]]
- [[src/Kit/Tensor/Ops/LinalgAdv]]
- [[src/Kit/Tensor/Ops/LinalgEx]]
- [[src/Kit/Tensor/Ops/LinalgComplete]]
- [[src/Kit/Tensor/Ops/SpectralExt]]
- [[src/Kit/Tensor/Ops/Signal]]
- [[src/Kit/Tensor/Sparse/SparseOps]]
