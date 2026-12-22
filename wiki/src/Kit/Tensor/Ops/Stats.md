---
type: module
path: "@root/src/Kit/Tensor/Ops/Stats.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, statistics]
aliases: [Stats, Statistical Operations]
---

# Stats

> `@Kit.Tensor.Ops.Stats`: descriptive statistics, order statistics, covariance, correlation, and arg-extrema.

## Purpose

Provides native statistical operations over tensors: mean, variance, standard deviation (biased and unbiased), median, linear-interpolated quantile, covariance, Pearson correlation, and axis-wise `argmax`/`argmin`.

## Interface

### Signatures

```pudu
export fn mean(tensor: &Tensor) -> Fallible[Float64]
export fn variance(tensor: &Tensor, unbiased: Bool) -> Fallible[Float64]
export fn std(tensor: &Tensor, unbiased: Bool) -> Fallible[Float64]
export fn quantile(tensor: &Tensor, q: Float64) -> Fallible[Float64]
export fn median(tensor: &Tensor) -> Fallible[Float64]
export fn covariance(left: &Tensor, right: &Tensor, unbiased: Bool) -> Fallible[Float64]
export fn correlation(left: &Tensor, right: &Tensor) -> Fallible[Float64]
export fn argmax(tensor: &Tensor, axis: Int) -> Fallible[Tensor]
export fn argmin(tensor: &Tensor, axis: Int) -> Fallible[Tensor]
```

### Governance

- Empty tensors are refused with `InvalidArgument`.
- Unbiased variance/covariance on a 1-element tensor is refused with `InvalidArgument`.
- `quantile` refuses `q` outside `[0, 1]`.
- `quantile` and `median` answer NaN when any value is NaN.

- `std` reads `Elementary.sqrt`, so an undefined variance gives an undefined standard deviation.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`, [[src/Kit/Tensor/Ops/Order]], [[src/Kit/Tensor/Ops/Reduce]].
- **Consumed by:** `Kit.Training`, `Kit.Inference`, `test/Kit/TensorTest`.

## Algorithm

- `mean` uses `Lanes.sum` divided by count.
- `variance` computes two-pass centered sum of squares over `Std.Lanes` (`Lanes.addScalar`, `Lanes.dot`) for numerical stability.
- `quantile` takes the sorted positions from [[src/Kit/Tensor/Ops/Order]] `ranked`, returns NaN when any value is NaN, and otherwise linearly interpolates at `q * (n - 1)`.
- `argmax` / `argmin` delegate to `Reduce.argmax` and `Reduce.argmin`, so one definition exists. The first NaN wins, and the result is an `Int64`-typed index tensor.

## Negative Logic (Prohibited Paths)

- Do not use single-pass $E[X^2] - E[X]^2$ variance (catastrophic cancellation).

## Depth

DEPTH DEEP. Clean statistical primitives with numerical stability and explicit error bounds.

## Grill Log

- **Q:** Should `argmax`/`argmin` return `Int64` tensors?
  **A:** Yes, matching standard index tensor convention across losses and decoding. _Rationale:_ direct compatibility with classification targets and token IDs. _Rejected:_ `Float64` indices. **RESOLVED**
- **Q:** Why does `quantile` answer NaN for the whole result when one value is NaN?
  **A:** A quantile of a set with an unknown member is not known, and a value computed from the remaining members would look valid. _Rationale:_ failures stay visible. _Rejected:_ dropping NaN before ranking. **RESOLVED**
- **Q:** Why do `argmax` and `argmin` delegate to `Reduce` instead of keeping their own loop?
  **A:** `Reduce` already defines the first-occurrence rule and NaN handling, so a second loop could disagree with it on ties or NaN. _Rationale:_ one definition for argument search. _Rejected:_ a separate loop in `Stats`. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/TensorTest]] · [[test/Kit/OrderingTest]]
