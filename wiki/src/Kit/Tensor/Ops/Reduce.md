---
type: module
path: "@root/src/Kit/Tensor/Ops/Reduce.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, ops, reduce]
aliases: [Reduce, Kit.Tensor.Ops.Reduce]
---

# Reduce

> /** @Kit.Tensor.Ops.Reduce — reductions along one axis or over every element */

## Purpose

Collapses one axis or the whole tensor with sum, mean, maximum, minimum, or product, and locates arguments of extremes. The module promises binary64 accumulation regardless of dtype, NaN propagation through extremes and means, and first-occurrence tie-breaking for argument searches.

## Interface

### Signatures

```pudu
export type Reduction = | Sum | Mean | Max | Min | Product
export type RowReducer = Projection[Lanes.Lanes, Float64]

export fn along(op: Reduction, tensor: &Tensor, axis: Int, keep: Bool) -> Result[Tensor, KitError]
export fn all(op: Reduction, tensor: &Tensor) -> Result[Tensor, KitError]
export fn argmax(tensor: &Tensor, axis: Int, keep: Bool) -> Result[Tensor, KitError]
export fn argmin(tensor: &Tensor, axis: Int, keep: Bool) -> Result[Tensor, KitError]
export fn rowsAlong(tensor: &Tensor, axis: Int) -> Result[Lanes.Lanes, KitError]
export fn moveLast(axes: Int, axis: Int) -> Array[Int]
export fn reducedShape(shape: &Array[Int], axis: Int, keep: Bool) -> Array[Int]
export fn sumTo(tensor: &Tensor, target: &Array[Int]) -> Result[Tensor, KitError]
```

### Governance

- The row kernel for each reduction lives in the `REDUCERS` const table keyed by `Reduction`.
- Accumulation is binary64. The result is rounded onto the input dtype on write.
- Argument searches return the `Int64` dtype.
- Extremes of an empty axis or empty tensor are errors (`InvalidArgument`); argument searches on an empty axis are errors.

### Linkage

- **Requires:** `Std.Lanes` (sum, extremes, slicing, packed storage), `Std.Math.Float` (NaN tests, integer conversion), [[Callback]] (`Projection` alias for row reducers), [[DType]] (Int64), [[Error]], [[Precision]] (rounding, infinity), [[Shape]] (axis normalization, shape removal), [[Tensor]] (record, lanes, wrap), [[View]] (axis permutation)
- **Consumed by:** [[Linalg]] (softmax maximum and sum), [[Join]] (row extraction along an axis)

## Algorithm

1. **Along an axis.** Normalize the axis and look up the row reducer. Build the rows with the axis moved last. Reject extremes of an empty axis. For each outer row, slice its run, reduce it, and collect results. Compute the reduced shape and round onto the dtype.
2. **Over all elements.** Look up the reducer. Reject extremes of an empty tensor. Reduce the full lane run and wrap a rank-zero result.
3. **Argument search.** Normalize the axis and reject empty axes. For each row, scan from the second column, replacing the best index only when a candidate is strictly better or the best so far is NaN and the candidate is not. Store the index as a float and wrap with `Int64`.
4. **Rows along an axis.** When the axis is already last, return the tensor's lanes. Otherwise permute the axis to the end and take its lanes.
5. **Move last.** Produce the permutation that keeps other axes in order and appends the chosen axis.
6. **Maximum and minimum row kernels.** Use the lane extreme when there is one. If the run contains NaN, return NaN. An empty run returns minus or plus infinity.
7. **NaN detection.** A NaN sum is a cheap witness. Only then scan elements for NaN.
8. **Mean row kernel.** Sum divided by count. An empty run produces NaN from zero over zero.
9. **Product row kernel.** Multiply elements from one. An empty run yields one.
10. **Sum to a target shape.** Reject a target with more axes than the tensor. For each axis, the wanted extent is the leading broadcast axis (one) or the matching target extent; an axis whose wanted extent is one and whose have extent differs is summed keeping the axis; any other disagreement is a `ShapeMismatch`. The result is reshaped to `target`.

## Negative Logic (Prohibited Paths)

- Do NOT accumulate in the input dtype. Accumulation is binary64.
- Do NOT drop NaN from extremes or means. NaN must reach the output.
- Do NOT replace an argument-search tie rule with last-occurrence. First occurrence wins.
- Do NOT reduce an empty axis through `along` for extremes; the error path is part of the contract.
- Do NOT add a reduction without its row kernel in `REDUCERS`.
- Do NOT silently drop mismatched axes in `sumTo`; only leading axes and axes of extent one may be summed away.

## Edge Cases

- Mean of an empty run is NaN.
- Sum of an empty run is zero; product of an empty run is one.
- Max or min over an empty axis returns `InvalidArgument`; over a non-empty axis containing NaN returns NaN.
- Argument search with a NaN candidate and a non-NaN best replaces best; a NaN best is never replaced.
- Argument search over an empty axis returns `InvalidArgument`.
- `keep` sets the reduced axis to one instead of removing it.
- An axis of extent zero with other extents non-zero yields outer row count from the shape without the axis.

## Depth

DEPTH status MODERATE. Five row kernels, two argument walks, and one axis-moving helper. The unit is shallow per function but centralizes the NaN and empty-axis rules. Deletion test: removing the module duplicates NaN propagation in softmax and every reducing caller.

## Grill Log

- **Q:** Should extremes propagate NaN or skip it?
  **A:** Propagate. A NaN in the run makes the extreme NaN. _Rationale:_ skipping hides invalid numerical state from the caller. _Rejected:_ skipping NaN (silent data loss). **Status:** RESOLVED

- **Q:** Which precision should accumulation use?
  **A:** Binary64 for every dtype, rounding onto the input dtype once at the end. _Rationale:_ intermediate rounding compounds error across long axes. _Rejected:_ accumulating in the input dtype (error grows with axis length). **Status:** RESOLVED

- **Q:** How should ties in argmax and argmin be broken?
  **A:** First occurrence. _Rationale:_ matches the common convention and makes results deterministic regardless of walk direction. _Rejected:_ last occurrence (no reason for the asymmetry). **Status:** RESOLVED

- **Q:** Should reducing an empty axis answer the identity or an error?
  **A:** Sum and product answer their identities and mean answers NaN; extremes and argument searches answer an error. _Rationale:_ extremes have no identity, so an error is the only honest answer. _Rejected:_ returning infinity for an empty maximum (hides the empty input). **Status:** RESOLVED

- **Q:** Why does `sumTo` exist in Reduce rather than in autograd?
  **A:** Summing a broadcast operand back to its source shape is a tensor-level operation used by any caller that broadcasts. _Rationale:_ backward rules and raw tensor code share one implementation of the reduction-to-shape rule. _Rejected:_ duplicating the axis walk in the backward rules. **Status:** RESOLVED

## Variants

- Row kernels in a table versus a match: the table keeps dispatch consistent with [[Elementwise]]. Chosen table.
- Argument search returning an `Int64` tensor versus a list: the tensor form composes with the rest of the unit. Chosen tensor.

## Referenced by

[[Linalg]] · [[Join]]
