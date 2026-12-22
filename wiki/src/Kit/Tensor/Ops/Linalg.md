---
type: module
path: "@root/src/Kit/Tensor/Ops/Linalg.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, linalg, deep]
aliases: [Linalg, Kit.Tensor.Ops.Linalg]
---

# Linalg

> /** @Kit.Tensor.Ops.Linalg — matrix products, batched over leading axes, and normalized exponentials */

## Purpose

Provides the batched matrix product and the two normalized exponentials (softmax and log-softmax) along an axis. The module promises a product that broadcasts leading batch axes, promotes rank-one operands, propagates non-finite values identically on both kernel paths, and reports every failed kernel step as an `KitError`. The exponentials are stabilized by subtracting the row maximum.

## Interface

### Signatures

```pudu
export fn matmul(left: &Tensor, right: &Tensor) -> Fallible[Tensor]
export fn matmulT(left: &Tensor, right: &Tensor) -> Fallible[Tensor]
export fn concatAll(pieces: &Array[Lanes.Lanes]) -> Lanes.Lanes
export fn softmax(tensor: &Tensor, axis: Int) -> Fallible[Tensor]
export fn logSoftmax(tensor: &Tensor, axis: Int) -> Fallible[Tensor]
```

### Governance

- A product goes first to [[Products]] when the host has the operating system's routine. Otherwise the lane forms run: dot-per-cell when `n <= k` and `k >= 32`, row accumulation with axpy otherwise.
- `matmulT` takes the same route: [[Products]] when available, otherwise one dot per cell of the transposed right operand.
- A batched product multiplies each batch by the same route and joins the batch results pairwise with `concatAll`.
- Both lane paths perform the same arithmetic, zero factors included. A zero factor times an infinite or NaN value yields NaN on either path. The routine may differ from the lane forms in the last bits, since its summation order is its own.
- A failed kernel step is an error, never a substituted value: a dot or axpy length mismatch is `ShapeMismatch`, a failed run slice is `OutOfBounds`, and a failed filled block is `InvalidArgument`.
- Softmax and log-softmax compose [[Elementwise]] and [[Reduce]] operations; they do not own exponential arithmetic.
- The result dtype of `matmul` is the promotion of the two operand dtypes.
- `concatAll` is the only pairwise-halving joiner. Its callers are the row path of `matmul` (product row assembly), the join of batch results when the routine is used, and the row gather of `Join.indexSelect` (row selection). `Join.concat` does not use it.

- The logarithm of a total reads `Elementary.log`, so an undefined total gives an undefined result.

### Linkage

- **Requires:** `Std.Lanes` (dot, axpy, slicing, concatenation, filling), `Std.Option` (pattern unwrap of kernel results), [[Products]] (the operating system's dense product, when the host has it), [[DType]] (promotion), [[Error]], [[Shape]] (broadcast, validation, rendering), [[Elementwise]] (subtraction, exponential, logarithm, division), [[Reduce]] (maximum and sum along an axis), [[Tensor]] (record, lanes, wrap), [[View]] (rank-one unsqueeze, expansion, transpose)
- **Consumed by:** [[Join]] (row gather through `concatAll`)

## Algorithm

1. **Matmul validation.** Reject rank-zero operands. Read `m`, `k`, and `n` from the last two axes after promoting rank-one operands: a left vector becomes a row, a right vector a column.
2. **Inner dimension check.** The right operand's second-to-last extent must equal `k`, else `ShapeMismatch`.
3. **Batch broadcast.** Broadcast the leading axes of both operands. Expand each operand to batch plus its matrix shape.
4. **Kernel choice.** If the host has the routine, [[Products]] computes each batch. Otherwise, if `n <= k` and `k >= 32`, run the dot path; else run the row path.
5. **Dot path.** Transpose the right operand so its columns are contiguous. Pre-slice the `n` right columns once per batch, then for each row and column take the dot of the left row and pre-sliced right column. A dot whose operands differ in length is `ShapeMismatch`; no zero is substituted.
6. **Row path.** Pre-slice the `k` right rows once per batch. Process output rows in 4-row blocks `(row, row + 1, row + 2, row + 3)` when four rows remain, then 2-row pairs and a single-row tail, reusing each right row slice across accumulators in exact left-to-right order. Start from zero runs of length `n`, apply every left factor including zero via `Lanes.axpy`, and assemble output rows with `concatAll` (bypassing `concatAll` when only one row is produced).
6b. **Transposed matmul (`matmulT`).** When the host has the routine, [[Products]] computes the product with the right operand read turned. Otherwise, pre-slice left rows once (`m` slices) and right rows once (`n` slices) when `m > 1`, then compute exact row dot products with `Lanes.dot` without materializing a transposed copy of `right`.
7. **Restore shape.** Remove the axis inserted for a rank-one left operand and the axis inserted for a rank-one right operand. Round onto the promoted dtype.
8. **Concatenation by halving.** Batch results from the routine, and output rows on the lane path, are joined by `concatAll`, which repeatedly joins adjacent pairs until one run remains. An odd trailing run is carried to the next level. Each lane is copied once per level.
9. **Softmax.** Subtract the maximum along the axis (kept), exponentiate, sum along the axis (kept), and divide.
10. **Log-softmax.** Subtract the maximum, exponentiate, sum, take the logarithm of the sum, and subtract it from the shifted tensor. No quotient is formed.

## Negative Logic (Prohibited Paths)

- Do NOT skip the maximum subtraction in softmax or log-softmax. It is the overflow guard.
- Do NOT add a third matmul kernel without the same `n <= k` selection rule being revisited.
- Do NOT skip zero factors on the row path. Skipping them drops the NaN that a zero times infinity produces and makes the two paths disagree.
- Do NOT form the softmax quotient before the logarithm in log-softmax; use the difference form.
- Do NOT hand-roll exponentials here; use the [[Elementwise]] operations.
- Do NOT replace a failed dot, axpy, slice, or filled block with zero, an empty run, or an unchanged accumulator. Return the `KitError`.

## Edge Cases

- Rank-one by rank-one matmul yields a rank-zero result after both inserted axes are removed.
- A batch of zero size yields an empty product of the batch shape.
- A zero factor against an infinite value yields NaN on both paths. A zero factor against a NaN yields NaN on both paths.
- A row whose maximum is minus infinity makes the shifted values NaN and the softmax NaN. A row with plus infinity gives NaN for the same reason.
- A dot or axpy length mismatch returns `ShapeMismatch` with the two lane counts in the message.
- A run slice outside the lanes returns `OutOfBounds`; a filled block with an invalid width returns `InvalidArgument`.

## Depth

DEPTH status DEEP. Two public product kernels, one concatenation helper, and two exponentials share a single shifting helper. Callers see a matrix product with batch broadcasting. Deletion test: removing the module forces every model layer to reimplement batch broadcasting, kernel choice, and overflow-safe normalization.

## Grill Log

- **Q:** Which kernel should the product use?
  **A:** Dot-per-cell when `n <= k`, row accumulation with axpy otherwise. _Rationale:_ when the output row is narrow, dots over contiguous columns are fewer launches; when the inner dimension is narrow, accumulating scaled right rows is cheaper. _Rejected:_ a single kernel (leaves one of the two shapes slow). **Status:** RESOLVED

- **Q:** Should the row path skip zero factors?
  **A:** No. Every left factor is applied, so `0 * infinity` is NaN on the row path as it is on the dot path. _Rationale:_ kernel choice must not change the result; a skipped factor silently drops a non-finite value from the right operand. _Rejected:_ skipping zero factors for speed (the two paths then disagreed on non-finite input). **Status:** RESOLVED

- **Q:** What does a failed kernel step return?
  **A:** An `KitError`: `ShapeMismatch` for a dot or axpy length mismatch, `OutOfBounds` for a failed run slice, `InvalidArgument` for a filled block with an invalid width. _Rationale:_ a zero or an empty run under a non-empty shape is a corrupt result that a caller cannot detect. _Rejected:_ substituting zero for a missing dot (hides the mismatch) and keeping the accumulator for a failed axpy (returns a plausible wrong product). **Status:** RESOLVED

- **Q:** Regression coverage for the two paths?
  **A:** `rowsNan` checks a zero factor against infinity on the row path, and `dotsNan` checks the same product on the dot path, both in TensorTest. _Rationale:_ each path is checked against the same expected NaN, so a future skip on either side fails a named rule. _Rejected:_ comparing the two paths only to each other (agreement passes when both are wrong). **Status:** RESOLVED

- **Q:** Should a sequence of runs join left to right in one pass?
  **A:** No. Runs join pairwise by halving so each lane is copied once per level. _Rationale:_ copying stays shallow. _Rejected:_ repeated pairwise joins from the left (quadratic copying as the list grows). **Status:** RESOLVED

- **Q:** Why can the routine's product differ from the lane forms in the last bits?
  **A:** The routine chooses its own summation order and rounds a product and its addition once, while the lane forms add in a fixed order. Checked on 498,109 cells with infinities, undefined values, signed zeros, and subnormals, every cell agreed within 1e-13 relative; only a product that overflows binary64 can differ in kind, giving infinity where the ordered sum is undefined. _Rationale:_ the routine is far faster and the difference is bounded by the rounding of the sum. _Rejected:_ forcing the lane forms on every host, which gives up the routine's speed for an order nobody can observe. **RESOLVED**
- **Q:** Which callers use `concatAll`?
  **A:** Three: the row path of `matmul`, which assembles output rows, the join of batch results from the routine, and `Join.indexSelect`'s row gather, which assembles selected rows. `Join.concat` does not use it; it assembles one buffer in a single pass. _Rationale:_ both callers join lane runs of equal width, the shape the halving joiner is built for. _Rejected:_ one halving join inside `concat` (it joins interleaved segments, not runs). **Status:** RESOLVED

- **Q:** How is the softmax made stable?
  **A:** Subtract the row maximum before exponentiating. _Rationale:_ exponentials of large inputs overflow otherwise, and subtracting a constant from a row leaves the normalized result unchanged. _Rejected:_ no shift (overflow for large logits). **Status:** RESOLVED

- **Q:** Should log-softmax form the quotient and then take its logarithm?
  **A:** No. It computes the logarithm of the sum and subtracts it from the shifted values. _Rationale:_ the difference form avoids underflow of small probabilities. _Rejected:_ softmax followed by logarithm (loses precision for tiny probabilities). **Status:** RESOLVED

- **Q:** How are rank-one operands handled?
  **A:** A left vector is read as a row and a right vector as a column; the inserted axis is removed from the result. _Rationale:_ this is the standard vector-matrix convention and keeps one code path. _Rejected:_ separate vector kernels (duplicate code for the same arithmetic). **Status:** RESOLVED

## Variants

- Dot path versus row path: chosen by the `n <= k` rule. Using only one path was rejected for the reason in Grill Log item 1.
- Softmax with a stored quotient versus log-softmax with a difference: both exist because the logarithm form is needed for losses.

## Referenced by

[[Join]]
[[test/Kit/ProductReferenceTest]]
