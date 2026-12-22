---
type: module
path: "@root/src/Kit/Core/Numeric/ErrorFunction.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, error-function]
aliases: [ErrorFunction, erf, erfc, erfinv]
---

# ErrorFunction

> `@Kit.Core.Numeric.ErrorFunction`: the Gaussian error function `erf`, its complement `erfc`, and its inverse `erfinv`, on binary64 scalars.

## Purpose

The tensor special functions and the exact GELU of the BERT encoder read their error function from this module, so both use one definition. Each of the three functions maps a Float64 to a Float64. `erfc` is computed from its own expansions rather than as `1 - erf`, so it keeps its relative accuracy in the upper tail until it underflows. `erfinv` starts from a closed-form estimate and refines it with Halley steps whose residual is formed so that it stays accurate near both ends of the interval.

## Interface

### Signatures

```pudu
export fn erf(x: Float64) -> Float64
export fn erfc(x: Float64) -> Float64
export fn erfinv(y: Float64) -> Float64
```

### Governance

- `erf` and `erfc` accept any Float64. NaN input returns NaN.
- `erfinv` returns NaN for NaN input and for `|y| > 1`, `+Inf` for `y = 1`, `-Inf` for `y = -1`, and `y` itself for `y = 0`, so the sign of a zero is kept.
- The functions return values; none of them refuses or raises. Invalid input is reported by NaN, not by an error.
- The module holds no state. Its coefficients are module constants (`CENTRE_P`, `CENTRE_Q`, `SHOULDER_P`, `SHOULDER_Q`, `NEAR_P`, `NEAR_Q`, `FAR_P`, `FAR_Q`) and are not configurable.

### Linkage

- **Requires:** `Std.Math.Float` (absolute value, square root, logarithm, exponential, pi, machine epsilon, and the bit view of a Float64 used to split arguments) and `Std.Option` (`unwrapOr`, for the fallbacks of the closed-form estimate).
- **Consumed by:** [[src/Kit/Tensor/Ops/Special]] (`Erf`, `Erfc`, `Erfinv`, and `Ndtr`, where `Ndtr` evaluates `0.5 * erfc(-x / sqrt(2))`) and [[src/Kit/Arch/Language/Bert]] (the exact Gaussian GELU).

## Algorithm

Module constants: `CENTRE = 0.84375`, `SHOULDER = 1.25`, `TAIL_SPLIT = 1 / 0.35`, `UNDERFLOW = 28`, and `AT_ONE`, the value of `erf(1)` rounded to 24 bits, which the shoulder expansion corrects.

### erf

1. NaN returns NaN. Otherwise let `a = |x|`; the sign of `x` is applied to the result at the end.
2. Four ranges on `a`:
   1. `a < 0.84375`: `erf(x) = x + x * P(z) / Q(z)` with `z = x * x`. `P` has degree 4 and `Q` degree 5 in `z`.
   2. `0.84375 <= a < 1.25`: `erf = AT_ONE + P(s) / Q(s)` with `s = a - 1`. `P` and `Q` have degree 6 in `s`.
   3. `1.25 <= a < 28`: `erf = 1 - tail(a)`.
   4. `a >= 28`: `tail(a)` is `0`, so `erf` is exactly `1` in magnitude.
3. `tail(a)` for `1.25 <= a < 28` is `exp(-a*a - 0.5625 + R(1/a^2)) / a`, evaluated on a split argument. Let `u` be `a` with its low 32 mantissa bits cleared, so `u*u` is exact. Then `exp(-a*a) = exp(-u*u) * exp((u - a) * (u + a))`, and the code forms `exp(-u*u - 0.5625) * exp((u - a) * (u + a) + R) / a`. `R` is the near rational function (degree 7 over degree 8 in `1/a^2`) for `a < 1/0.35` and the far rational function (degree 6 over degree 7) for `a >= 1/0.35`.

### erfc

1. NaN returns NaN.
2. For `a < 0.84375`, two forms split at `x = 0.25`:
   - `x < 0.25`: `erfc = 1 - (x + x * P(z) / Q(z))`.
   - `x >= 0.25`: `erfc = 0.5 - ((x - 0.5) + x * P(z) / Q(z))`.
3. For `0.84375 <= a < 1.25`: `erfc = 1 - AT_ONE - shoulder(a)` when `x > 0`, and `1 + AT_ONE + shoulder(a)` when `x <= 0`, where `shoulder(a) = P(s) / Q(s)` with `s = a - 1`.
4. For `a >= 1.25`: `erfc = tail(a)` when `x > 0`, and `2 - tail(a)` when `x <= 0`. `tail` is the same function as in `erf`.
5. Beyond `a = 28`, `tail` is `0`, so `erfc(x) = 0` for `x >= 28` and `erfc(x) = 2` for `x <= -28`.

### erfinv

1. NaN input, or `|y| > 1`, returns NaN. `|y| = 1` returns `y / 0`, which is `+Inf` or `-Inf`. `y = 0` returns `y`.
2. Starting value, for `a = |y|`:
   - `a < 0.01`: `a / (2 / sqrt(pi))`.
   - Otherwise a closed form with constant `0.147`: let `L = ln((1 - a) * (1 + a))`, `h = 2 / (pi * 0.147) + L / 2`, and the start is `sqrt(sqrt(h*h - L / 0.147) - h)`. A failed logarithm or square root falls back to `0` or to `a` through `unwrapOr`.
3. Up to five Halley steps on `f(x) = erf(x) - a` when `a < 0.5`, and on the tail residual `f(x) = (1 - a) - erfc(x)` when `a >= 0.5`. The step is `d = f / (2 / sqrt(pi) * exp(-x*x))`, and the update is `x <- x - d / (1 + x * d)`, which is one Halley step for `erf`. The loop stops early when `|d| <= x * epsilon`.
   - For `a >= 0.5` the subtraction `1 - a` is exact, since the two operands lie within a factor of two of each other (Sterbenz lemma). The tail residual therefore carries no rounding from forming `1 - a`.
4. The sign of `y` is applied to the result.

## Negative Logic (Prohibited Paths)

- Do NOT evaluate `erfc` as a continued fraction. The number of steps needed depends on the argument, so its cost and error are not fixed. See the Grill Log.
- Do NOT compute `erfc` as `1 - erf` in the tail. The result is small there, so the subtraction cancels its leading digits.
- Do NOT square an argument before the exponential. Use the split form, which keeps the squared term exact.
- Do NOT clamp `erfinv` to `[-1, 1]`. Out-of-range input returns NaN so the caller sees the error.
- Do NOT take a per-call dispatch on dtype or kind. The module is defined on Float64 only; the tensor layer handles dtype.

## Edge Cases

- `erf(0)` is `0` and `erf(-0.0)` is `-0.0`.
- `erf(x)` for `|x| >= 28` is exactly `1` or `-1`.
- `erfc(x)` for `x >= 28` is `0` and for `x <= -28` is `2`. For positive `x` below 28 the tail value is positive.
- `erfinv(1)` is `+Inf` and `erfinv(-1)` is `-Inf`. Values with `|y|` near 1 are resolved by the tail residual.
- `erfinv` of a value outside `[-1, 1]` is NaN. NaN in any input returns NaN.

## Accuracy Evidence

- [[test/Kit/SpecialReferenceTest]] compares `erf`, `erfc`, and `erfinv`, reached through [[src/Kit/Tensor/Ops/Special]], with independent reference values at relative tolerance `1e-12`. The check is `|found - expected| <= 1e-12 * |expected|` on each listed point; no expected value in the test is zero.
- The reference points are a fixed list that straddles each range boundary. The test asserts no bound over the whole domain beyond those points.

## Depth

DEPTH DEEP. Three public functions over shared rational expansions, one split-argument exponential, and one estimate-and-refine inverse. Deletion test: removing the module forces `Special` and `Bert` to each restate an error function, and each copy would carry its own tail behaviour.

## Grill Log

- **Q:** Why does the error function live in core and not in the tensor unit?
  **A:** The tensor kernels and the language models both need one definition. The lowest shared layer is the only place where both can import it without a cycle, since the tensor unit depends on core and not the reverse. _Rationale:_ one definition means one accuracy and one tail behaviour across the package. _Rejected:_ placing it in `Kit.Tensor.Ops`, where `Bert` would depend upward on the tensor unit. **RESOLVED**
- **Q:** Why not a continued fraction for `erfc`?
  **A:** The number of steps a continued fraction needs depends on where the argument falls, so its cost and its error are not fixed by the method. The rational expansions on fixed ranges have a fixed operation count. _Rationale:_ a fixed operation count. _Rejected:_ the continued fraction. **RESOLVED**

## Variants

- Rejected: a single rational approximation over the whole domain. One set of coefficients does not serve the centre, the shoulder, and the tail, so the module uses separate expansions for each range.

## Referenced by

- [[src/Kit/Tensor/Ops/Special]]
- [[src/Kit/Arch/Language/Bert]]
- [[src/Kit/Core/_MOC]]
- [[test/Kit/SpecialReferenceTest]]
