---
type: module
path: "@root/src/Kit/Autograd/Ops/Structure.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, ops, structure]
aliases: [Structure, Kit.Autograd.Ops.Structure]
---

# Structure

> `@Kit.Autograd.Ops.Structure`: differentiable products, shape changes, sums, and row gathers.

## Purpose

Records the differentiable structural operations: matrix products, reshape, permutation and transpose, broadcast and reduction pairs, and row gather/scatter-add. Broadcasting and summing are recorded as duals; gather and scatter-add are the same pair for embedding rows and index selection.

## Interface

### Signatures

```pudu
export fn matmul(tape: &Tape, left: &Var, right: &Var) -> Result[(Tape, Var), KitError]
export fn reshape(tape: &Tape, input: &Var, target: &Array[Int]) -> Result[(Tape, Var), KitError]
export fn permute(tape: &Tape, input: &Var, order: &Array[Int]) -> Result[(Tape, Var), KitError]
export fn transpose(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn inverse(order: &Array[Int]) -> Array[Int]
export fn broadcastTo(tape: &Tape, input: &Var, target: &Array[Int]) -> Result[(Tape, Var), KitError]
export fn sumTo(tape: &Tape, input: &Var, target: &Array[Int]) -> Result[(Tape, Var), KitError]
export fn sumAlong(tape: &Tape, input: &Var, axis: Int, keep: Bool) -> Result[(Tape, Var), KitError]
export fn sum(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn meanAlong(tape: &Tape, input: &Var, axis: Int, keep: Bool) -> Result[(Tape, Var), KitError]
export fn mean(tape: &Tape, input: &Var) -> Result[(Tape, Var), KitError]
export fn sliceAxis(tape: &Tape, input: &Var, axis: Int, start: Int, stop: Int) -> Result[(Tape, Var), KitError]
export fn gather(tape: &Tape, input: &Var, indices: &Array[Int]) -> Result[(Tape, Var), KitError]
export fn scatterAdd(tape: &Tape, input: &Var, indices: &Array[Int], extent: Int) -> Result[(Tape, Var), KitError]
```

### Governance

- Recorded matrix products need operands of rank two or more; rank-one algebra is available on raw tensors only.
- Shape-changing operations store the source shape or order in `Params` so the backward rule needs no closure.
- `broadcastTo` and `sumTo` are identity on equal shapes and record nothing.
- `gather` selects leading rows through [[Join]] `indexSelect`; `scatterAdd` adds them back through `indexAdd`, accumulating repeated indices.
- `meanAlong` and `mean` are implemented as sum followed by a recorded scalar scale; no separate mean rule exists.
- `sliceAxis` records the bounds after resolution, not the bounds as given. Negative bounds count from the end, and bounds past the extent are clamped with the same `View.clampIndex` that the forward slice uses, so the gradient has the input's shape.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[Arith]], [[Linalg]], [[Reduce]], [[Join]], [[View]], [[Shape]], [[Tensor]].
- **Consumed by:** [[Backward]], [[Composite functions]], [[Gradcheck]], and neural layers.

## Algorithm

1. `matmul` validates rank, calls `Linalg.matmul`, records one `MatrixProduct`.
2. `reshape`, `permute`, `transpose` apply the view operation and record the result as a dense tensor when needed; `reshape` stores the input shape, `permute` stores the order.
3. `broadcastTo` expands and makes contiguous, storing the source shape; `sumTo` calls `Reduce.sumTo`, storing the input shape.
4. `sumAlong` normalizes the axis, reduces with `Reduce.along`, and records axis, keep flag, and source shape.
5. `meanAlong` scales the axis sum by the reciprocal of the axis extent; `mean` scales the full sum by the reciprocal of the element count; both refuse an empty extent.
6. `gather` calls `Join.indexSelect` on axis zero and records indices and source shape; `scatterAdd` calls `Join.indexAdd` and records the same.
7. `inverse` returns the permutation undoing a permutation.

## Negative Logic (Prohibited Paths)

- Do NOT record a node when `broadcastTo` or `sumTo` has nothing to change.
- Do NOT mean over an empty extent; return `InvalidArgument` instead of dividing by zero.
- Do NOT scatter rows without bounds checking; `Join.indexAdd` owns the refusal.
- Do NOT compute `transpose` with a raw view underneath the tape without recording the permutation.

## Edge Cases

- `transpose` needs rank at least two; lower ranks fail with `InvalidArgument`.
- `sumTo` accepts only targets that match trailing axes or reduce leading axes; other shapes fail with `ShapeMismatch`.
- `scatterAdd` with more indices than source leading rows fails with `ShapeMismatch`; repeated indices sum.
- `gather` preserves trailing axes of the source tensor.
- `sliceAxis` with negative or overlong bounds gives a gradient with the input's shape: the input `[1, 2, 3, 4]` sliced with bounds `-3, -1` gives `[0, 1, 1, 0]`, and a stop of 9 clamps to 4.

## Depth

DEPTH MODERATE. The module centralizes the params conventions every structural backward rule reads. Deletion test: each caller would record raw `Tape` nodes and drift on params.

## Grill Log

- **Q:** Why record a transpose as a permutation rather than a separate op? **A:** Transpose is the last-two-axis permutation; its backward rule is the same inverse permutation. _Rationale:_ one op and one rule. _Rejected:_ a transpose node carrying no params. **RESOLVED**
- **Q:** Why implement mean from sum and scale? **A:** The gradient rules already cover sum and scalar multiplication. _Rationale:_ fewer op kinds and higher-order gradients compose automatically. _Rejected:_ separate mean scalar and rule with a cached count. **RESOLVED**
- **Q:** Why record gather only on leading rows? **A:** Row gather and scatter-add are exact duals and cover embeddings, timestep selection, and patch extraction. _Rationale:_ the index list lives in params, not in a tensor input. _Rejected:_ a general axis gather with tensor indices. **RESOLVED**
- **Q:** Why does `sliceAxis` record resolved bounds instead of the bounds as given? **A:** The backward rule scatters the gradient into the input's shape, and it needs the positions the forward slice actually read. Raw bounds such as `-3` or `9` do not name those positions without the extent. _Rationale:_ the backward rule needs no extent, and it matches the forward slice exactly. _Rejected:_ recording raw bounds and resolving them again in the backward rule. **RESOLVED**

## Variants

- Rejected: broadcasting as an elementwise broadcast flag without a recorded `broadcastTo`; explicit dual ops keep every backward rule a table entry.

## Referenced by

[[Backward]] · [[Composite functions]] · [[Gradcheck]]
