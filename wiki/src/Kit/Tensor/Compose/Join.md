---
type: module
path: "@root/src/Kit/Tensor/Compose/Join.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, compose]
aliases: [Join, Kit.Tensor.Compose.Join]
---

# Join

> /** @Kit.Tensor.Compose.Join — concatenation, stacking, splitting, padding, and index selection */

## Purpose

Combines tensors along an axis and splits or selects from them. This is the top tier of the tensor unit. The module promises that joined results are dense and rounded onto the promoted dtype, and that every shape mismatch is reported before any data moves.

## Interface

### Signatures

```pudu
export fn concat(parts: &Array[Tensor], axis: Int) -> Result[Tensor, KitError]
export fn stack(parts: &Array[Tensor], axis: Int) -> Result[Tensor, KitError]
export fn split(tensor: &Tensor, axis: Int, sizes: &Array[Int]) -> Result[Array[Tensor], KitError]
export fn pad(tensor: &Tensor, axis: Int, before: Int, after: Int, value: Float64) -> Result[Tensor, KitError]
export fn indexSelect(tensor: &Tensor, axis: Int, indices: &Array[Int]) -> Result[Tensor, KitError]
export fn indexAdd(source: &Tensor, indices: &Array[Int], extent: Int) -> Result[Tensor, KitError]
```

### Governance

- Every operation validates all shapes before constructing output.
- The output of `concat`, `stack`, `pad`, and `indexSelect` is dense (`Tensors.contiguous`).
- `split` returns views, sharing lanes with the input; it copies nothing.
- The top tier imports only lower tiers: [[Linalg]], [[Reduce]], [[View]], [[Tensor]].

### Linkage

- **Requires:** `Std.Lanes` (packed storage, slicing, filling), [[DType]] (promotion), [[Error]], [[Precision]] (padding value rounding), [[Shape]] (axis normalization, validation, rendering), [[Linalg]] (`concatAll`, the pairwise halving joiner used by row gathers only), [[Reduce]] (axis movement and row extraction), [[Tensor]] (record, contiguous copy), [[View]] (permutation, slicing, axis insertion)
- **Consumed by:** higher tiers of the tensor unit and the models built on it (not imported by any tensor module in this unit)

## Algorithm

1. **Concat validation.** Reject an empty list. Normalize the axis against the first part's rank. For each part, require equal extents on every other axis, promote the dtype, and sum the extents along the axis.
2. **Concat assembly.** Move the axis last with `Reduce.moveLast`. Extract each part's rows along that axis as plain arrays. For each outer row, emit that row's segment from every part in order into one buffer. This is a single interleaving pass; no pairwise halving is applied.
3. **Concat restore.** Wrap the buffer under the moved shape with the promoted dtype, undo the move with the inverse permutation, and return a dense copy.
4. **Stack.** Require every part to have an identical shape. Insert a new axis at `axis` in each part with `View.unsqueeze`, then concatenate along that axis.
5. **Split.** Normalize the axis. Reject negative sizes. Take consecutive slices with `View.slice`. Require the sizes to sum to the axis extent.
6. **Pad.** Reject negative amounts. Normalize the axis. Build a filled block of `before` extent, the tensor itself, and a filled block of `after` extent, then concatenate them along the axis.
7. **Index select.** Normalize the axis. Bounds-check every index before building anything. When the axis is zero and the tensor is contiguous, gather whole rows as lane runs and join them with `Linalg.concatAll`. Otherwise slice each index as a single-element view and concatenate. An empty index list returns a zero-extent tensor.
8. **Index add.** Require `source` to have one leading row per index. Bounds-check every index against `extent`, build one lane position per element of each row at `index * width + column`, allocate zero lanes of `extent * width`, scatter-add the lanes, and wrap the result under the source shape with its leading extent replaced by `extent`. Repeated indices accumulate.

## Negative Logic (Prohibited Paths)

- Do NOT concatenate parts whose non-axis extents differ. The check runs before assembly.
- Do NOT return a view from `concat`, `stack`, `pad`, or `indexSelect`. Those results are dense.
- Do NOT select rows from a non-contiguous tensor with the lane-run path; use slices.
- Do NOT overwrite rows in `indexAdd`; repeated indices add into the same row so gradient accumulation is exact.
- Do NOT import a tier above Compose. This module is the top of the unit.
- Do NOT join parts in `concat` through `Linalg.concatAll`. `concat` assembles one buffer directly. `concatAll` is used only where lane runs are gathered, namely the row gather of `indexSelect`.

## Edge Cases

- `concat` with a zero extent on the joined axis uses the shape count without that axis for the outer count.
- `stack` with an empty list is rejected; with rank-zero parts it stacks into rank one.
- `split` with an empty size list is rejected because the sizes cannot sum to a non-zero extent. A zero extent with an empty list succeeds.
- `indexSelect` with an empty index list returns a tensor whose axis extent is zero.
- `indexAdd` rejects a rank-zero source, an index count different from the leading extent, and any index outside `0..extent`.
- `indexSelect` on an extent-zero axis rejects any index, because every index is out of range.
- `pad` with both amounts zero returns the tensor as a dense copy through `concat` of one part.
- Joining parts of different dtypes promotes to the common dtype before rounding.
- Pairwise halving applies only to `Linalg.concatAll`, which the row gather of `indexSelect` uses. `concat` assembles one buffer directly in a single row-interleaving pass, so its copy count is one pass over the output.

## Depth

DEPTH status MODERATE. Five operations; the one substantial helper is `concat`, which all others delegate to. Deletion test: removing the module forces every model to reimplement axis validation and dense joining.

## Grill Log

- **Q:** Should a join validate every shape before copying data?
  **A:** Yes. The first pass checks every part, and the buffer is built only after all checks pass. _Rationale:_ a late failure would waste the copy and leave no partial result. _Rejected:_ validating while copying (a failure midway discards work). **Status:** RESOLVED

- **Q:** Should `split` copy its pieces?
  **A:** No. Each piece is a slice view sharing lanes with the input. _Rationale:_ split is metadata-only in the same way as [[View]]. _Rejected:_ copying each piece (unnecessary for read-only use). **Status:** RESOLVED

- **Q:** Should `concat` return a dense result?
  **A:** Yes. The result passes through a dense copy so every downstream kernel sees a contiguous tensor. _Rationale:_ joined data is freshly assembled, and dense results keep later layout checks cheap. _Rejected:_ returning the permuted intermediate (non-contiguous result for every caller to handle). **Status:** RESOLVED

- **Q:** How should many tensors be joined so that copying stays shallow?
  **A:** `concat` assembles one buffer directly. Row gathers in `indexSelect` join their lane runs pairwise through `Linalg.concatAll`, which halves the number of runs at each level. _Rationale:_ the general case interleaves one segment per part into every outer row, which a single pass does directly; row gathers are runs of equal width, which the halving joiner handles. _Rejected:_ left-to-right repeated joins (quadratic copying), and routing `concat` through the halving joiner (it would split one buffer into runs that must be re-interleaved). **Status:** RESOLVED

- **Q:** Why scatter-add instead of row replacement for gradient flow?
  **A:** Accumulation is the exact transpose of row gather. _Rationale:_ repeated indices and shared rows must collect every contribution, which a replacement would silently drop. _Rejected:_ overwrite semantics. **Status:** RESOLVED

## Variants

- `indexSelect` with a contiguous row gather versus per-index slices: the row gather is chosen for the axis-zero contiguous case (embedding lookups); slices cover every other case.
- `stack` implemented as unsqueeze then concat versus a dedicated kernel: reuses the validated concat path. Chosen reuse.

## Referenced by

Higher tiers of the tensor unit (none inside this unit).
