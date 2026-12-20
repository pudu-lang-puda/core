---
type: module
path: "@root/src/Kit/Training/Engine/FastLinear.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, fastlinear, momentum, permutation, deep]
aliases: [FastLinear, Kit.Training.Engine.FastLinear]
---

# FastLinear

> /** @Kit.Training.Engine.FastLinear — explicit-gradient prepared Linear trainer, stateful momentum SGD, checked epoch permutations, and column-split matmul */

## Purpose

Provides zero-tape, explicit-gradient full-batch Linear training (`preparedFit`, `momentumFit`) with hoisted `X^T` and `ones` invariants, verified bijection epoch permutations (`checkedPermutation`, `verifyPermutation`), and disjoint column-split matmul (`columnSplitMatmul`) for low-overhead native C11 execution.

## Interface

### Signatures

```pudu
export type MomentumState = { weight: Tensor, bias: Tensor, velWeight: Tensor, velBias: Tensor, steps: Int, learningRate: Float64, beta: Float64 }

export fn linearForward(x: &Tensor, w: &Tensor, b: &Tensor) -> Result[Tensor, KitError]
export fn linearSse(x: &Tensor, y: &Tensor, w: &Tensor, b: &Tensor) -> Result[Float64, KitError]
export fn preparedFit(x: &Tensor, y: &Tensor, w: &Tensor, b: &Tensor, lr: Float64, steps: Int) -> Result[(Tensor, Tensor), KitError]
export fn momentumFit(state: &MomentumState, x: &Tensor, y: &Tensor, steps: Int) -> Result[MomentumState, KitError]
export fn checkedPermutation(n: Int, seed: Int) -> Result[Array[Int], KitError]
export fn verifyPermutation(perm: &Array[Int], n: Int) -> Bool
export fn columnSplitMatmul(x: &Tensor, left: &Tensor, right: &Tensor) -> Result[(Tensor, Tensor), KitError]
export fn mlpForward(x: &Tensor, w1: &Tensor, b1: &Tensor, w2: &Tensor, b2: &Tensor) -> Result[Tensor, KitError]
export fn mlpStep(x: &Tensor, y: &Tensor, w1: &Tensor, b1: &Tensor, w2: &Tensor, b2: &Tensor, lr: Float64) -> Result[(Tensor, Tensor, Tensor, Tensor), KitError]
```

### Governance

- All inputs are validated for finiteness (`Tensors.allFinite`) and matching 2D matrix shapes before stepping.
- `preparedFit` hoists `View.t(x)` and `ones[1, m]` once outside the `steps` loop and updates weights and biases via native `Std.Lanes.axpy`.
- `verifyPermutation` checks that `perm.length() == n` and every index `0..n-1` appears exactly once.

### Linkage

- **Requires:** `Std.Lanes`, `Std.Math.Float`, `Std.Option`, [[Error]], [[DType]], [[Stream]], [[View]], [[Elementwise]], [[Linalg]], [[Tensor]]
- **Consumed by:** Native benchmarks, deterministic replay workflows, and qualification tests

## Algorithm

1. `linearForward` tiles `b` across `m` rows in `O(log m)` `Lanes.concat` steps and adds it in one whole-lane `Lanes.add` pass.
2. `preparedFit` precomputes `xt = Tensors.contiguous(&View.t(x)?)` and `ones = [1, m]` of `1.0`. Each step computes `pred = x @ w + b`, `res = pred - y`, `wSum = xt @ res`, `bSum = ones @ res`, and fused `w = axpy(w, -2.0 * lr, wSum)`, `b = axpy(b, -2.0 * lr, bSum)`.
3. `momentumFit` updates `vel = beta * vel + grad` and `param = param - lr * vel`, advancing `state.steps`.
4. `checkedPermutation` runs deterministic Fisher-Yates swaps seeded by `Streams.seeded(seed)` and asserts `verifyPermutation`.

## Negative Logic (Prohibited Paths)

- Do NOT accept non-finite inputs, negative learning rates, or `beta` outside `[0.0, 1.0)`.
- Do NOT allocate an autograd tape inside `preparedFit` or `momentumFit`.

## Edge Cases

- `steps == 0` returns the input parameters unchanged.
- `checkedPermutation(0, seed)` returns `Ok([])` and `verifyPermutation(&[], 0) == true`.

## Depth

DEPTH status DEEP. Delivers sub-millisecond native C11 explicit-gradient training with hoisted invariants, full optimizer state persistence, and bijection-checked dataset shuffling.

## Grill Log

- **Q:** Why keep `FastLinear` separate from the tape-based `Trainer`?
  **A:** Tape-based autograd supports arbitrary dynamic graphs, while explicit-gradient `preparedFit` eliminates tape allocation and transpose recomputation for tight native loops and deterministic replay benchmarks. **Status:** RESOLVED

## Referenced by

[[Training]]
