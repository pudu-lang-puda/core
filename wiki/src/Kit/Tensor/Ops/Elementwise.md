---
type: module
path: "@root/src/Kit/Tensor/Ops/Elementwise.pudu"
fidelity: Active
subsystem: "[[Numerical primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, ops, elementwise, deep]
aliases: [Elementwise, Kit.Tensor.Ops.Elementwise]
---

# Elementwise

> /** @Kit.Tensor.Ops.Elementwise — broadcasting binary, unary, and comparison kernels */

## Purpose

Applies closed sets of binary, unary, and comparison operations to tensors with broadcasting. Each operation has a scalar reference definition in a kind-keyed table; native whole-buffer lane kernels accelerate a subset. The module promises that results are computed in binary64 and rounded onto the promoted dtype, and that the scalar definitions are the oracle the native kernels are checked against.

## Interface

### Signatures

```pudu
export type Binary = | Add | Subtract | Multiply | Divide | Maximum | Minimum | Power
export type Unary = | Negate | Absolute | SquareRoot | Floor | Exp | Log | Tanh | Sigmoid | Relu | Silu | GeluTanh | Reciprocal | Square | Sine | Cosine | ReciprocalSquareRoot
export type Compare = | Equal | NotEqual | Less | LessEqual | Greater | GreaterEqual
export type LaneKernel = Pairwise[Lanes.Lanes, Option[Lanes.Lanes]]
export type Scalar2 = Combine[Float64]
export type Scalar1 = Transform[Float64]

export fn binary(op: Binary, left: &Tensor, right: &Tensor) -> Fallible[Tensor]
export fn withScalar(op: Binary, tensor: &Tensor, value: Float64) -> Fallible[Tensor]
export fn unary(op: Unary, tensor: &Tensor) -> Fallible[Tensor]
export fn referenceUnary(op: Unary, value: Float64) -> Fallible[Float64]
export fn referenceBinary(op: Binary, left: Float64, right: Float64) -> Fallible[Float64]
export fn compare(op: Compare, left: &Tensor, right: &Tensor) -> Fallible[Tensor]
export fn choose(mask: &Tensor, whenTrue: &Tensor, whenFalse: &Tensor) -> Fallible[Tensor]
export fn maskedFill(tensor: &Tensor, mask: &Tensor, value: Float64) -> Fallible[Tensor]
```

### Governance

- Dispatch goes through `const` tables keyed by the operation enum: `BINARY`, `BINARY_LANES`, `UNARY`, `UNARY_LANES`, `COMPARE`. No if-ladder selects an operation.
- Every operation that has a native kernel also has a scalar definition. The table entry for an operation with no native kernel is the only definition.
- Dtype promotion uses `Dtypes.promote`. Comparisons answer a `Bool` tensor.
- Operands are broadcast with `Shape.broadcast`; stretched operands come from `View.expand`.

### Linkage

- **Requires:** `Std.Lanes` (whole-buffer kernels), `Std.Math.Float` (NaN tests, transcendental functions), [[Callback]] (`Pairwise`, `Combine`, `Transform`, `Projection` aliases for kernels and scalar definitions), [[DType]] (promotion, Bool), [[Error]], [[Precision]] (rounding, infinity), [[Shape]] (broadcast), [[Tensor]] (record, lanes, wrap), [[View]] (operand expansion)
- **Consumed by:** [[Linalg]] (softmax and log-softmax kernels)
- **Table shape:** `UNARY_LANES` is `Map[Unary, Projection[Lanes.Lanes, Lanes.Lanes]]`; the scalar tables hold `Scalar2` and `Scalar1` values.

## Algorithm

1. **Binary.** Broadcast the two shapes. Materialize each operand as lanes of the common shape (expanded when needed). Promote the dtype. If the binary has a native lane kernel and that kernel succeeds, round and wrap its output. For `Maximum` and `Minimum`, the native kernel runs only when neither operand holds NaN, which is tested by the NaN test of each operand's sum, and the pairwise reference runs otherwise. Other binaries walk the operands pairwise with the scalar definition from `BINARY`.
2. **Binary with scalar.** Add, subtract (as addition of the negated value), and multiply use lane kernels directly. Other operations map the scalar definition over the elements.
3. **Unary.** Use the native lane kernel from `UNARY_LANES` when one exists (negate, absolute, square root, floor, rectifier). Otherwise map the scalar definition from `UNARY` over the elements. A missing table entry returns `UnsupportedOperation`.
4. **Reference.** `referenceUnary` and `referenceBinary` look up the scalar definition and apply it to one value. Backends are checked against these.
5. **Compare.** Broadcast and materialize both operands, then run the lane kernel from `COMPARE` over the two runs. Each comparison is built from the sign of a difference and from whether both sides are defined, so no pair is visited on its own. The result is wrapped as `Bool`. Runs of unequal length are refused with `ShapeMismatch`.
6. **Choose.** Broadcast the two value tensors together, then broadcast the mask against that. Promote the value dtype. Pick from the first value where the mask is non-zero, else from the second.
7. **Masked fill.** Build a rank-zero filler holding the value rounded onto the tensor dtype, then call `choose` with the mask.

## Negative Logic (Prohibited Paths)

- Do NOT select an operation with an if-ladder or a `show()`-keyed dispatch. Use the const tables.
- Do NOT add a native lane kernel without its scalar definition in the table. The scalar definition is the oracle.
- Do NOT store a result without rounding it onto the dtype (`wrapRounded`).
- Do NOT compute a comparison result in a non-Bool dtype.
- Do NOT broadcast operands by copying elements. Use `View.expand`.

## Edge Cases

- Division by zero returns an IEEE infinity or NaN, not an error.
- `maximumPair` and `minimumPair` propagate NaN by returning the sum, which is NaN when either input is NaN. `Maximum` and `Minimum` propagate NaN as a whole: the native kernel is used when neither operand holds NaN, and the reference definition is used otherwise, because the native kernel answers the number when one side is NaN.
- `Relu` keeps NaN in the native kernel and in the reference, so a NaN input stays NaN.
- `powerPair` returns NaN where the real power is undefined.
- `logOne` returns minus infinity at zero and NaN below zero.
- `sigmoidOne` evaluates on the branch that cannot overflow.
- `choose` treats any non-zero mask value as true, including NaN, and selects over whole lanes.
- Comparisons: NaN is unequal to every value, itself included, and is ordered with nothing, so each ordering answers zero against it. Infinities compare equal to themselves. Signed zeros compare equal.
- `withScalar` with `Subtract` negates the constant before the lane kernel.
- `relu` native kernel clamps at zero with an infinite upper bound.

## Depth

DEPTH status DEEP. Four operation enums, five dispatch tables, and a small set of pairwise and broadcast helpers present one call per kind. The fast and reference paths are kept consistent by the table structure. Deletion test: removing the module scatters broadcast, promotion, rounding, and oracle definitions across every elementwise caller.

## Grill Log

- **Q:** How are operations dispatched?
  **A:** Through `const` tables keyed by the operation enum, each entry holding a prebuilt function value. No if-ladder or string key selects an operation. _Rationale:_ adding an operation is one table row, and the scalar oracle and native kernel sit side by side. _Rejected:_ match-based dispatch in each function (duplicates the operation list across five functions). **Status:** RESOLVED

- **Q:** Which operations get a native whole-buffer kernel?
  **A:** Those where a lane kernel exists in the lanes module: add, subtract, multiply, divide, maximum, minimum, negate, absolute, square root, floor, and the rectifier. Others walk elements with the scalar definition. _Rationale:_ a single pass over packed lanes is the fast path; the scalar path keeps coverage without duplicating kernels. _Rejected:_ hand-written kernels for every operation (no measured gain for transcendental functions). **Status:** RESOLVED

- **Q:** Should a failing native kernel error out?
  **A:** No. A native kernel returning no result falls back to the scalar definition for that operation. _Rationale:_ the scalar path is always correct, so fallback preserves results. _Rejected:_ returning an error (turns a performance path into a correctness path). **Status:** RESOLVED

- **Q:** Why check for NaN before the native maximum and minimum kernels, when the kernel is faster?
  **A:** The native kernel drops a NaN operand in favour of the other side, so a failed computation would look like a valid number. A check on each operand first sends a NaN input to the reference definition, which propagates it, so the failure stays visible in the result. **RESOLVED**

- **Q:** Why is a difference safe for ordering?
  **A:** Two unequal finite binary64 values never subtract to zero, because subnormals are kept, so the sign of `b - a` alone decides `a < b`. Infinities and NaN are handled by the definedness test: an infinity minus itself is NaN, and NaN is above nothing, so neither side counts as below the other, and equality holds because both sides are defined. _Rationale:_ each comparison is one subtraction, one sign test, and one definedness mask over whole lanes. _Rejected:_ a per-pair comparison, which costs a call per element. **RESOLVED**

- **Q:** Should NaN propagate through maximum and minimum?
  **A:** Yes, by returning the sum of the pair when either is NaN. _Rationale:_ a NaN input must not silently disappear in a reduction or clamp. _Rejected:_ choosing the non-NaN operand (hides invalid data). **Status:** RESOLVED

## Variants

- Scalar definitions in a table versus per-operation functions: the table is chosen so the reference and native paths share one key. Per-function dispatch was rejected for duplication.
- Comparisons answering `Bool` versus `Int` lanes: `Bool` keeps the dtype self-describing. Chosen `Bool`.

## Referenced by

[[Linalg]]
[[test/Kit/CompareReferenceTest]]
