---
type: module
path: "@root/src/Kit/Classical/Geometry/Components.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, geometry, pca]
aliases: [Components, Kit.Classical.Geometry.Components]
---

# Components

> `@Kit.Classical.Geometry.Components`: principal components of a tensor, from its singular value decomposition.

## Purpose

Finds the directions of greatest spread in the rows. Projection gives the coordinates in those directions. Reconstruction maps the coordinates back, and loses the directions that were not kept.

## Interface

### Signatures

```pudu
export type Components = { mean: Array[Float64], directions: Array[Array[Float64]], variances: Array[Float64] }

export fn fitComponents(features: &Tensor, count: Int) -> Fallible[Components]
export fn project(components: &Components, features: &Tensor) -> Fallible[Tensor]
export fn reconstruct(components: &Components, projected: &Tensor) -> Fallible[Tensor]
```

### Governance

- The features must be a rank-two tensor with at least one row and one column. Any other shape is refused with `ShapeMismatch`. Values that are not finite are refused with `InvalidArgument`.
- `count` must be at least one and at most the smaller of the row count minus one and the column count. Other values are refused with `InvalidArgument`. The bound by rows follows from the variances, which divide by the row count minus one.
- The mean is the column mean. The directions are the leading rows of the right factor of the singular value decomposition of the centred matrix. The covariance matrix is not formed.
- `variances` are the squared singular values divided by the row count minus one, for the kept directions.
- In each direction, the entry of largest magnitude is made positive. A tie goes to the first such entry. This fixes the sign of each direction.
- `project` answers the rows less the mean, multiplied by the directions. `reconstruct` answers the scores multiplied by the directions, plus the mean.
- A width that differs from the fitted width is refused with `ShapeMismatch`. A score width that differs from `count` is refused with `ShapeMismatch`.
- A centred matrix of zero is not refused. Its directions then come from the decomposition and are not unique.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (`matrixOf`, `rowsOf`, `tensorOf`), [[src/Kit/Tensor/Ops/Eigen]], [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. Compute the column means and subtract them.
2. Compute the singular value decomposition of the centred matrix.
3. Keep the first `count` right singular vectors as directions, and their singular values.
4. For each direction, find the largest entry by absolute value and flip the direction if that entry is negative.
5. Compute the variances from the singular values.

## Negative Logic (Prohibited Paths)

- Do NOT take the eigenvectors of the covariance matrix. Squaring the data loses precision for small directions.
- Do NOT leave signs free. A sign that changes between fits would make the scores hard to compare.

## Edge Cases

- `count` equal to the column count keeps every direction, and reconstruction is exact up to rounding when the row count allows that many directions.
- A single row has no spread, so `count` is refused for any value.

## Depth

DEPTH MODERATE. Three functions over one record. The sign rule and the singular-value route are the parts that a caller would otherwise choose differently.

## Grill Log

- **Q:** Why is the singular value decomposition used and not the covariance matrix?
  **A:** Forming the covariance squares the condition number. The decomposition keeps the small directions accurate. _Rejected:_ the covariance eigenproblem. **RESOLVED**
- **Q:** Why does the largest entry decide the sign?
  **A:** A fixed sign rule makes the scores comparable between fits. _Rejected:_ leaving the sign as the solver returns it. **RESOLVED**
- **Q:** Why are variances divided by the row count minus one?
  **A:** That is the unbiased sample variance of the scores. _Rejected:_ the row count. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[test/Kit/ClassicalTest]]
