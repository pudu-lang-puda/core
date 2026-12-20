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
export fn mean(tensor: &Tensor) -> Result[Float64, KitError]
export fn variance(tensor: &Tensor, unbiased: Bool) -> Result[Float64, KitError]
export fn std(tensor: &Tensor, unbiased: Bool) -> Result[Float64, KitError]
export fn quantile(tensor: &Tensor, q: Float64) -> Result[Float64, KitError]
export fn median(tensor: &Tensor) -> Result[Float64, KitError]
export fn covariance(left: &Tensor, right: &Tensor, unbiased: Bool) -> Result[Float64, KitError]
export fn correlation(left: &Tensor, right: &Tensor) -> Result[Float64, KitError]
export fn argmax(tensor: &Tensor, axis: Int) -> Result[Tensor, KitError]
export fn argmin(tensor: &Tensor, axis: Int) -> Result[Tensor, KitError]
```

### Governance

- Empty tensors are refused with `InvalidArgument`.
- Unbiased variance/covariance on a 1-element tensor is refused with `InvalidArgument`.
- `quantile` refuses `q` outside `[0, 1]`.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Kit.Core.Errors.Error`, `Kit.Core.Types.DType`, `Kit.Core.Types.Shape`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** `Kit.Training`, `Kit.Inference`, `test/Kit/TensorTest`.

## Algorithm

- `mean` uses `Lanes.sum` divided by count.
- `variance` computes two-pass centered sum of squares over `Std.Lanes` (`Lanes.addScalar`, `Lanes.dot`) for numerical stability.
- `quantile` sorts values via merge sort and linearly interpolates at `q * (n - 1)`.
- `argmax` / `argmin` iterate slices along the normalized axis and return `Int64`-typed index tensors.

## Negative Logic (Prohibited Paths)

- Do not use single-pass $E[X^2] - E[X]^2$ variance (catastrophic cancellation).

## Depth

DEPTH DEEP. Clean statistical primitives with numerical stability and explicit error bounds.

## Grill Log

- **Q:** Should `argmax`/`argmin` return `Int64` tensors?
  **A:** Yes, matching standard index tensor convention across losses and decoding. _Rationale:_ direct compatibility with classification targets and token IDs. _Rejected:_ `Float64` indices. **RESOLVED**

## Referenced by

[[src/Kit/Tensor/_MOC]] · [[test/Kit/TensorTest]]
