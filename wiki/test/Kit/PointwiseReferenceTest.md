---
type: test
path: "@root/test/Kit/PointwiseReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, pointwise, reference, edge-values]
---

# PointwiseReferenceTest

Qualification suite for the elementwise functions of the tensor unit. The file holds one suite, `PointwiseReference`, with one test case, "elementwise functions answer independent references". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each call is one record of type `Case`: a name, the call's result, the expected shape, and the expected values. The expected values are literal data in the test, computed independently of the code under test. Each record is checked on its shape and on every value.

A call that must be refused is a separate record kind: it is run through `accepted`, which reports the call when it answers a value instead of a refusal.

## Reference data

The records are grouped by function family. Each group is a function that returns an array of records.

| Group | Covers |
| ----- | ------ |
| `extremes` | Unary functions near their zeros, ones, and twos, and far from zero: `expm1`, `log1p`, `sinh`, `tan`, `asin`, `atan`, `asinh`, `atanh`, `erf`, `erfinv`, `sinc`, `digamma`, `lgamma`, `tanh`, `acosh`, `acos`, `logit`, `cosh`, `erfc`, `exp2`, `i0`. It also holds the binary edges: `atan2`, `logaddexp`, `logaddexp2`, `remainder`, `fmod`, `hypot`, `copysign`, `maximum`, and `minimum`. |
| `functions` | Unary functions: the inverse trigonometric and hyperbolic functions, `ceil`, `floor`, `trunc`, `frac`, `sign`, `signbit`, `reciprocal`, `log2`, `log10`, and the special functions listed above. |
| `pairs` | Binary functions: `atan2`, `logaddexp`, `logaddexp2`, `remainder`, `fmod`, `copysign`, `hypot`, `heaviside`, `xlogy`, `fmax`, `fmin`, `maximum`, and `minimum`. |
| `direct` | Aliases of the unary functions (`neg`, `sqrt`, `rsqrt`, `sin`, `cos`, `exp`, `log`, `pow`), comparisons, `arctan2`, and the bitwise operations. |
| `extrema` | `amin` and `amax` over rows and columns, and `amax` with undefined input. |
| `logic` | `logicalNot`, `addcdiv`, `nanToNum`, `isnan`, `isinf`, `isfinite`, `isclose`, the comparisons, the logical operations, and `max` and `min`, with undefined input. |
| `ranges` | `clampMin`, `clampMax`, `floorDivide` (with negative input), `cumulativeTrapezoid`, `isposinf`, `isneginf`, `bucketize` (left and right), `trueDivide`, and `floatPower`. |
| `methods` | Method-parity helpers (`newZeros`, `newOnes`, `newFull`, `newTensor`, `reshapeAs`, `viewAs`, `nbytes`, `isSameSize`, `tolist`), `diagonal` above and below the main one, `movedim`, `swapdims`, `msort`, `prod`, `any`, and `fix`. |

The records are fixed points: values next to each function's zeros, ones, and limits, plus values far from them.

## Refusals

`refusals` runs three calls that must be refused:

| Call | Refusal |
| ---- | ------- |
| A comparison of tensors with unmatched shapes | Refused. |
| An axis outside the tensor's rank | Refused. |
| A reshape to another element count | Refused. |

## Tolerance

A value agrees when it equals the expected value, or when `|found - expected| <= 1e-12 * |expected| + 1e-20`. The absolute term of `1e-20` covers values that are zero or very small. NaN agrees with NaN only. The shape must match exactly.

## Rules

The rules are built by `Rules.schema` over the `ReferenceFacts` record, which holds two lists of lines.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `mismatches` | `mismatches` | Every call answers its reference values and shape. |
| `refusals` | `refusals` | Every call outside the domain of its operation is refused. |

## Diagnostic

Each mismatch, and each refusal that was answered, is written to the error stream as one line that names the call, the answer found, and the expected answer. A call whose record itself failed reports the failure message in place of the answer. The failures of the test run are written after those lines.

## Scope

- The suite reaches the elementwise functions through the tensor unit: [[src/Kit/Tensor/Ops/Math]], [[src/Kit/Tensor/Ops/Special]], [[src/Kit/Tensor/Ops/NumericExt]], [[src/Kit/Tensor/Ops/Direct]], [[src/Kit/Tensor/Ops/Methods]], and [[src/Kit/Tensor/Ops/Bitwise]].
- The scalar formulas under those functions are checked through the tensor lift, and not by calling the scalar modules directly. See [[src/Kit/Core/Numeric/Elementary]] and [[src/Kit/Core/Numeric/Gamma]].
- Not covered: every function in the unit. The suite checks the groups listed above.

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Math]]
- [[src/Kit/Tensor/Ops/Special]]
- [[src/Kit/Core/Numeric/Elementary]]
- [[src/Kit/Core/Numeric/Gamma]]
