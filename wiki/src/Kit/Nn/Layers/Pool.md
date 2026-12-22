---
type: module
path: "@root/src/Kit/Nn/Layers/Pool.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, layers, pool]
aliases: [Pool, Kit.Nn.Layers.Pool]
---

# Pool

> `@Kit.Nn.Layers.Pool`: max and average pooling over spatial tensors with shared window geometry.

## Purpose

Builds parameter-free pooling modules over `[N, C, *spatial]` tensors using window geometry from [[Patches]]. Max pooling selects the flattened index of the largest valid element in each window and gathers through recorded autograd gather, so gradients route to the selected positions. Average pooling gathers every window position, multiplies by a constant weight mask of `1 / validCount`, and sums the window axis through a recorded axis sum.

## Interface

### Signatures

```pudu
export type PoolSpec = { kernel: Array[Int], stride: Array[Int], padding: Array[Int], rounding: Rounding }

export fn maxPoolOf(name: Str, spec: &PoolSpec) -> Module
export fn avgPoolOf(name: Str, spec: &PoolSpec) -> Module
export fn maxPool(name: Str, kernel: &Array[Int], stride: &Array[Int], padding: &Array[Int]) -> Module
export fn avgPool(name: Str, kernel: &Array[Int], stride: &Array[Int], padding: &Array[Int]) -> Module
export fn maxPool1d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
export fn avgPool1d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
export fn maxPool2d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
export fn avgPool2d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
export fn maxPool3d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
export fn avgPool3d(name: Str, kernel: Int, stride: Int, padding: Int) -> Module
```

### Governance

- Pooling modules carry no parameters; their stores are empty.
- `PoolSpec` holds one extent per spatial axis for `kernel`, `stride`, and `padding`, and a `Rounding` from [[Patches]]. `maxPoolOf` and `avgPoolOf` build the module from a spec.
- `maxPool` and `avgPool` use `Down` rounding, which drops a last window that hangs over the end of the input. With `Up`, a window that hangs over the end is kept, as long as it starts inside the input or its leading padding. This is ceiling pooling.
- Window geometry is validated on every forward through [[Patches]]; invalid kernel, stride, padding, rank, or all-padded windows fail with `KitError`.
- Max pooling compares values in row-major logical order; ties keep the first position. Padded positions are never candidates.
- Average pooling divides by the number of valid positions in each window, excluding padding.
- The output shape is `[N, C, *outSpatial]`.

### Linkage

- **Requires:** [[Kit]], [[Patches]], [[Structure]], [[Tape]], [[Tensor]], [[Error]], [[Store]].
- **Consumed by:** vision models, tests.

## Algorithm

1. Each constructor builds an empty-store module whose step captures kernel, stride, and padding.
2. **Max:** call `Patches.roundedWindows` with unit dilation and the spec's rounding; read input values; for each `(channel plane, position)` scan kernel positions where the mask is one and keep the flattened index of the largest value; fail when a window has no valid position. Flatten the input by reshape, record gather with chosen indices, and reshape to `[N, C, *outSpatial]`.
3. **Avg:** call `Patches.roundedWindows` with the spec's rounding; build the constant weight mask `[positions, span]` with `1 / validCount` at valid entries and zero elsewhere, refusing an all-padded window before any gather; flatten and gather all window positions; reshape to `[N, C, positions, span]`; multiply and record `sumAlong` over the last axis; reshape to `[N, C, *outSpatial]`.

## Negative Logic (Prohibited Paths)

- Do NOT choose max indices from padded values; the mask decides validity.
- Do NOT average over padding positions; divide by valid counts only.
- Do NOT compute max pooling by raw tensor slicing outside the tape; gather records the exact backward route.
- Do NOT average an all-padded window; refuse it.

## Edge Cases

- Overlapping windows with stride smaller than kernel are allowed; max-pool gradients accumulate at shared selected positions, and average-pool weights overlap additively.
- A kernel equal to the spatial extent with matching stride yields one spatial position.
- Padding larger than needed for the last window can create an all-padded window when stride skips far; that forward fails with `InvalidArgument`.
- With `Up` rounding, a last window whose start lies at or beyond the input plus its leading padding is dropped, so the output extent does not grow.
- A window whose valid positions tie for the maximum selects the first one in row-major order.

## Depth

DEPTH MODERATE. Index selection, weight-mask construction, and the gather/sum pipeline live here. Deletion test: max and average pooling would each rebuild window coercion and output reshaping.

## Grill Log

- **Q:** Why pick max indices from host values instead of a recorded maximum reduction? **A:** The argmax is piecewise constant; gathering the selected element routes the gradient exactly and uses the existing gather rule. _Rationale:_ no new op and exact subgradient selection. _Rejected:_ a recorded max op with a custom rule. **RESOLVED**
- **Q:** Why exclude padding from the average divisor? **A:** Padding carries no data and should not bias pooled magnitudes at borders. _Rationale:_ border windows then average only real values, matching mask arithmetic. _Rejected:_ counting padding as zeros. **RESOLVED**

## Variants

- Rejected: adaptive pooling; window sizes derived from input sizes can be layered later on the same geometry contract.

## Referenced by

[[Kit.NnTest]] · [[test/Kit/LayerFeatureTest]]
