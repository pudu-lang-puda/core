---
type: test
path: "@root/test/Kit/SpecialReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, numeric, special, error-function]
---

# SpecialReferenceTest

Qualification suite for the error function of `Kit.Core.Numeric.ErrorFunction` as it is reached through the special functions of `Kit.Tensor.Ops.Special`. The file holds one suite, `SpecialReference`, with one test case, "special functions match the independent reference". That case passes when a `Rules` schema of four rules accepts the collected facts.

## Principle

Expected values are stored in the test as literal data. They come from an independent implementation, not from the code under test. Each function is applied to a tensor of inputs through `Special.specialUnary`, and each output is compared with its stored expected value.

## Reference data

`REFERENCES` holds six records. Each record pairs one `Special.SpecialUnary` kind with its input array and its expected array:

| Kind | Inputs | Notes |
| ---- | ------ | ----- |
| `Erf` | 40 | Negative and positive values, including `1e-300` and `1e-09`. Points just below and above `0.84375`, `1.25`, and `2.857...` (`1 / 0.35`) on both signs. |
| `Erfc` | 25 | Including `-2.0`, `-1e-09`, and the upper tail up to `26.0`, whose expected value is `5.66e-296`. |
| `Erfinv` | 20 | Values in `(-1, 1)` from `1e-09` to `0.999999999999`, both signs. |
| `Ndtr` | 9 | From `-37.0` to `3.0`. |
| `Lgamma` | 11 | From `-4.5` to `1000000.0`. |
| `I0` | 10 | From `0.1` to `500.0`. |

The six kinds hold 115 comparisons in all. The inputs are fixed points, not a dense grid. The suite does not check the underflow point of `erfc` or the input `28`, where `erfc` becomes zero.

## Rules

The rules are built by `Rules.schema` over the `SpecialFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `compared` | `compared` | More than 100 comparisons were made. |
| `agreement` | `disagreements` | No comparison is outside tolerance. |
| `limits` | `limitsHold` | `erfinv(1)` is `+Inf`, `erfinv(-1)` is `-Inf`, `erfinv(0)` is `0`, `erfinv(1.5)` is NaN, `erfc(40)` is `0`, and `erfc(-40)` is `2`. |
| `nan` | `nanKept` | `erf`, `erfc`, and `erfinv` each return NaN for a NaN input. |

## Tolerance

A comparison passes when `|found - expected| <= 1e-12 * |expected|`. The same relative tolerance applies to all six kinds. No expected value in `REFERENCES` is zero, so no absolute comparison is made.

## Coverage

| Group | Cases |
| ----- | ----- |
| Success | Every reference point of every kind is within tolerance. |
| Failure | `erfinv` outside `[-1, 1]` is NaN. NaN input returns NaN for `Erf`, `Erfc`, and `Erfinv`. |
| Regression | `erfinv(1)` and `erfinv(-1)` are infinite with their signs. `erfc` at `±40` takes its limit values. |
| Diagnostic | Each disagreement is written to the error stream as one line with the function kind, the input, the computed value, and the expected value. The relative error is not printed. If the reference run itself fails with an error, the `compared` rule fails and reports "scenario failed". |

## Scope

- The suite reaches the functions through `Kit.Tensor.Ops.Special`. It therefore covers [[src/Kit/Core/Numeric/ErrorFunction]] only through the tensor lift, and it does not call the scalar functions directly.
- `Erf`, `Erfc`, `Erfinv`, and `Ndtr` are checked on the points listed above. `Lgamma` and `I0` are checked on their own points in the same suite.
- Not covered: `Digamma`, the binary special kinds, the underflow point of `erfc`, and `erf(0)`, `erf(-0.0)`, which are not among the inputs.

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Core/Numeric/ErrorFunction]]
- [[src/Kit/Tensor/Ops/Special]]
