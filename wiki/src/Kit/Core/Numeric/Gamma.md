---
type: module
path: "@root/src/Kit/Core/Numeric/Gamma.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, gamma]
aliases: [Gamma, logGamma, digamma]
---

# Gamma

> `@Kit.Core.Numeric.Gamma`: the logarithm of the absolute gamma function and its derivative, the digamma function, on binary64 scalars.

## Purpose

The tensor special functions read their log-gamma and digamma from this module, so each caller uses one definition. Both functions vanish inside their domain, and a formula built for large arguments loses every digit there. The logarithm is therefore expanded around two, where it is zero, and shifted from there. Large arguments use the asymptotic series, and negative arguments use the reflection formula with the argument reduced first.

## Interface

### Signatures

```pudu
export fn logGamma(x: Float64) -> Float64
export fn digamma(x: Float64) -> Float64
```

### Governance

- `logGamma` returns the logarithm of the absolute value of the gamma function. It returns `+Inf` at zero and at the negative whole numbers, and at both infinities it returns `+Inf`. NaN input returns NaN.
- `digamma` returns `-1/x` at zero, so `-Inf` at positive zero and `+Inf` at negative zero. It returns `+Inf` for `+Inf`, and NaN for NaN, for `-Inf`, and for the negative whole numbers.
- Both functions return values. Neither refuses or raises.
- The module holds no state. Its coefficient tables (`AROUND_TWO`, `LOG_TAIL`, `DERIVATIVE_TAIL`) and its constants (`ASYMPTOTIC`, `SLOPE_AT_TWO`, `HALF_LOG_TAU`) are module constants and are not exported.

### Linkage

- **Requires:** `Std.Math.Float` (absolute value, rounding, sine, cosine, `pi`, and the finiteness and NaN tests) and [[src/Kit/Core/Numeric/Elementary]] (`log`, `log1p`).
- **Consumed by:** [[src/Kit/Tensor/Ops/Special]], [[src/Kit/Tensor/Ops/SpecialExt]], and [[src/Kit/Research/Probabilistic/Distributions]].

## Algorithm

Module constants: `ASYMPTOTIC = 12`, `SLOPE_AT_TWO = 0.42278433509846713` (one minus the Euler constant), and `HALF_LOG_TAU`, half the logarithm of `2 pi`. The coefficient tables are: `AROUND_TWO`, the coefficients of the expansion of the logarithm about two; `LOG_TAIL`, the asymptotic logarithm in `1/x^2`; and `DERIVATIVE_TAIL`, the asymptotic derivative in `1/x^2`. A shared `polynomial` evaluates each table by Horner's rule, lowest power first.

### logGamma

1. NaN returns NaN. An infinite argument returns `+Inf`.
2. For `x >= 0.5`, the positive branch below applies.
3. For `x < 0.5`, let `offset = x - round(x)`. If `offset == 0`, the argument is a pole and the result is `+Inf`. If `|x| < 1e-20`, the result is `-log|x|`. Otherwise the reflection gives `log(pi / |sin(pi * offset)|) - logOfPositive(1 - x)`.
4. Positive branch, `logOfPositive(x)`:
   1. For `x < 1.5`, the result is `aroundTwo(x - 1) - log1p(x - 1)`. The expansion about two gives `log Gamma(x + 1)`, and `log x` is removed.
   2. For `1.5 <= x < 12`, the argument is shifted down by whole steps until it is at most `2.5`. Each step multiplies a running product by the shifted value. The result is `aroundTwo(shifted - 2) + log(product)`.
   3. For `x >= 12`, the result is `(x - 0.5)(log x - 1) - 0.5 + HALF_LOG_TAU + LOG_TAIL(1/x^2) / x`. This is the asymptotic series.
5. `aroundTwo(w) = w (SLOPE_AT_TWO + w P(w))`, where `P` is the polynomial in `AROUND_TWO`. It is used for `|w| <= 0.5`.

### digamma

1. NaN returns NaN. `+Inf` returns `+Inf`. Zero returns `-1/x`.
2. For `x < 0`, let `offset = x - round(x)`. If `offset == 0` or `x` is infinite, the result is NaN. Otherwise the reflection gives `digamma(1 - x) - pi cos(pi offset) / sin(pi offset)`.
3. For `x > 0`, the argument is shifted up by one until it is at least `12`, subtracting `1/x` at each step. The result is `sum + log(shifted) - 0.5 / shifted - (1/shifted^2) * D(1/shifted^2)`, where `D` is the polynomial in `DERIVATIVE_TAIL`.

## Negative Logic (Prohibited Paths)

- Do NOT evaluate the asymptotic series for arguments below `ASYMPTOTIC`. Below twelve the shift and the expansion about two are used.
- Do NOT evaluate `sin(pi * x)` for the reflection without first subtracting the nearest whole number. See the Grill Log.
- Do NOT return a finite value at a pole. `logGamma` returns `+Inf` and `digamma` returns NaN or an infinity at each pole.
- Do NOT take a per-call dispatch on dtype or kind. The module is defined on Float64 only.

## Edge Cases

- `logGamma(NaN)` is NaN. `logGamma(+Inf)` and `logGamma(-Inf)` are `+Inf`.
- `logGamma(0)` and `logGamma(x)` for each negative whole number `x` are `+Inf`.
- `logGamma(x)` for `0 < |x| < 1e-20` is `-log|x|`.
- `digamma(0)` is `-Inf` and `digamma(-0.0)` is `+Inf`.
- `digamma(+Inf)` is `+Inf`. `digamma(-Inf)` is NaN.
- `digamma(x)` for each negative whole number `x` is NaN.

## Accuracy Evidence

- [[test/Kit/PointwiseReferenceTest]] compares `logGamma` and `digamma`, reached through [[src/Kit/Tensor/Ops/Special]] and [[src/Kit/Tensor/Ops/SpecialExt]], with independently computed values at relative tolerance `1e-12` on a fixed list of points. The points include points next to each function's zeros and limits.
- The test claims no bound beyond those points.

## Depth

DEPTH DEEP. Two exported functions over one polynomial evaluator and three coefficient tables. The logarithm uses three regions, and the derivative uses two. Deletion test: removing the module forces `Special` and `SpecialExt` to each restate the expansion about two, and each copy would carry its own handling of the poles.

## Grill Log

- **Q:** Why expand the logarithm around two?
  **A:** The logarithm of the gamma function is zero at one and at two. A formula for large arguments cancels all its digits there, so the expansion starts at two, where the function vanishes, and the other zero at one follows from the recurrence. _Rationale:_ the expansion keeps its relative accuracy at the zeros. _Rejected:_ the large-argument formula across the whole domain. **RESOLVED**
- **Q:** Why reduce the argument before the reflection?
  **A:** For large `x`, the product `pi * x` rounds and `sin(pi * x)` loses the fraction of `x`, which alone determines the sine's value. Subtracting the nearest whole number first is exact, and it leaves an offset in `[-0.5, 0.5]` where the sine keeps its digits. _Rationale:_ the reflection needs the fractional part, and the reduction is the only exact way to keep it. _Rejected:_ applying the sine to the raw argument. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/Ops/Special]]
- [[src/Kit/Tensor/Ops/SpecialExt]]
- [[src/Kit/Research/Probabilistic/Distributions]]
- [[src/Kit/Random/Sources/Sampling]]
- [[src/Kit/Core/_MOC]]
- [[test/Kit/PointwiseReferenceTest]]
