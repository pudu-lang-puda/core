---
type: module
path: "@root/src/Kit/Core/Numeric/Elementary.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, elementary]
aliases: [Elementary, log1p, expm1, logAddExp, fmod, remainder]
---

# Elementary

> `@Kit.Core.Numeric.Elementary`: logarithms, hyperbolic inverses, and remainders on binary64 scalars that keep their digits near zeros and answer their limits.

## Purpose

The tensor kernels, the losses, and the distributions read their logarithms, their exponential-minus-one, their inverse hyperbolic functions, and their remainders from this module, so each caller reads one definition. The naive forms fail in two ways: they subtract nearly equal numbers close to a zero of the function, and they turn a limit such as `ln(0)` into an undefined value. Each function here is accurate relative to its own result and returns the limit where one exists.

## Interface

### Signatures

```pudu
export fn isSignNegative(x: Float64) -> Bool
export fn copySign(x: Float64, sign: Float64) -> Float64
export fn sqrt(x: Float64) -> Float64
export fn power(x: Float64, p: Float64) -> Float64
export fn larger(best: Float64, next: Float64) -> Float64
export fn log(x: Float64) -> Float64
export fn log2(x: Float64) -> Float64
export fn log10(x: Float64) -> Float64
export fn log1p(x: Float64) -> Float64
export fn expm1(x: Float64) -> Float64
export fn softplus(x: Float64) -> Float64
export fn logAddExp(a: Float64, b: Float64) -> Float64
export fn logSumExp(values: &Array[Float64], start: Int, stop: Int) -> Float64
export fn logit(p: Float64) -> Float64
export fn xlogy(x: Float64, y: Float64) -> Float64
export fn asin(x: Float64) -> Float64
export fn acos(x: Float64) -> Float64
export fn asinh(x: Float64) -> Float64
export fn acosh(x: Float64) -> Float64
export fn atanh(x: Float64) -> Float64
export fn fmod(a: Float64, b: Float64) -> Float64
export fn remainder(a: Float64, b: Float64) -> Float64
export fn roundEven(x: Float64) -> Float64
```

### Governance

- Every function except `logSumExp` is a pointwise kernel on Float64 scalars and returns a value. `logSumExp` reads a span of an array. None of them refuses or raises. Out-of-domain input is reported by NaN, and a limit is reported by an infinity.
- `log`, `log2`, and `log10` return minus infinity at zero and NaN for negative input.
- `fmod` returns NaN when the divisor is zero or NaN, or when the dividend is infinite. Its result takes the sign of `a`. `remainder` takes the sign of `b`.
- `isSignNegative` reports the sign bit, so it separates `-0.0` from `0.0`.
- `copySign` returns the magnitude of `x` with the sign bit of `sign`, so a negative zero as `sign` gives a negative result.
- `roundEven` returns NaN for NaN and an infinity for an infinity. For a finite argument it returns the nearest whole number, and a tie goes to the even neighbour.
- `sqrt` and `power` return `UNDEFINED` where the runtime refuses the root or the power, so a negative root or a negative base with a fractional power is undefined, never a number.
- `larger` returns an undefined value when either argument is undefined, so an undefined value wins a maximum and stays.
- `logSumExp` returns minus infinity for an empty span, and an undefined value when an element of the span is undefined.
- The module holds no state. Its constants (`UNDEFINED`, `INFINITE`, `SQUARE_DOMINATES`, `EXACT_QUOTIENT`) are module constants and are not exported.

### Linkage

- **Requires:** `Std.Math.Float` (absolute value, square root, logarithms, exponential, `atan2`, `fma`, `trunc`, `copysign`, and the finiteness and NaN tests) and `Std.Option` (`unwrapOr`, for the fallbacks of the logarithm and the square root).
- **Consumed by:** [[src/Kit/Core/Numeric/Gamma]], [[src/Kit/Tensor/Ops/Math]], [[src/Kit/Tensor/Ops/Special]], [[src/Kit/Tensor/Ops/SpecialExt]], [[src/Kit/Tensor/Ops/NumericExt]], [[src/Kit/Tensor/Ops/QuantSurface]], [[src/Kit/Nn/Layers/FunctionalSurface]], [[src/Kit/Nn/Layers/Compat]], [[src/Kit/Nn/Layers/ConvExt]], [[src/Kit/Nn/Layers/Functional]], [[src/Kit/Nn/Losses/Functional]], [[src/Kit/Nn/Losses/Ranking]], [[src/Kit/Quantization/Engine/Gptq]], [[src/Kit/Research/Probabilistic/Transforms]], [[src/Kit/Apps/Retrieval/VectorStore]], [[src/Kit/Arch/Modalities/DiffusionRl]], [[src/Kit/Inference/Sampling/Sampler]], [[src/Kit/Nn/Layers/BatchNormOps]], [[src/Kit/Nn/Layers/DropoutExt]], [[src/Kit/Nn/Layers/FunctionalExt]], [[src/Kit/Nn/Layers/FunctionalFinal]], [[src/Kit/Nn/Layers/GridAndPool]], [[src/Kit/Nn/Layers/PadOps]], [[src/Kit/Nn/Layers/Spatial]], [[src/Kit/Nn/Layers/Volumetric3d]], [[src/Kit/Nn/State/Parametrize]], [[src/Kit/Nn/State/Pruning]], [[src/Kit/Nn/State/Utils]], [[src/Kit/Optim/Engine/Muon]], [[src/Kit/Peft/Adapters/Trainer]], [[src/Kit/Research/Learning/Paradigms]], [[src/Kit/Tensor/Compose/Combine]], [[src/Kit/Tensor/Ops/Access]], [[src/Kit/Tensor/Ops/Bitwise]], [[src/Kit/Tensor/Ops/CopyViews]], [[src/Kit/Tensor/Ops/Decomp]], [[src/Kit/Tensor/Ops/Eigen]], [[src/Kit/Tensor/Ops/FinalCompat]], [[src/Kit/Tensor/Ops/FinalExt]], [[src/Kit/Tensor/Ops/Linalg]], [[src/Kit/Tensor/Ops/LinalgAdv]], [[src/Kit/Tensor/Ops/LinalgEx]], [[src/Kit/Tensor/Ops/LinalgExt]], [[src/Kit/Tensor/Ops/Stats]], [[src/Kit/Tensor/Ops/TensorOps]], [[src/Kit/Training/Engine/Transfer]], [[src/Kit/Training/Metrics/Residuals]], and [[src/Kit/Training/Ops/Qualification]].

## Algorithm

Module constants: `UNDEFINED` is NaN, `INFINITE` is `+Inf`, `SQUARE_DOMINATES = 1e9`, and `EXACT_QUOTIENT = 2^52`.

### Logarithms

1. `log`, `log2`, and `log10` call the runtime logarithm. When it refuses the argument, the fallback is `-Inf` at zero and NaN otherwise.
2. `log1p(x)` forms `u = 1 + x`. If `u == 1`, it returns `x`. If `u <= 0` or `u` is not finite, it returns `log(u)`. Otherwise it returns `log(u) * (x / (u - 1))`. The ratio `x / (u - 1)` recovers the part of `x` that rounding removed when `1 + x` was formed.
3. `expm1(x)` returns `exp(x) - 1` directly when `|x| > 1`. Otherwise it forms `u = exp(x)`. If `u == 1`, it returns `x`. Otherwise it returns `(u - 1) * (x / log(u))`, which applies the same correction to the exponential.
4. `softplus(x)` returns `x + log1p(exp(-x))` for `x > 0`, and `log1p(exp(x))` otherwise. The larger exponent is taken out first, so the exponential never overflows.
5. `logAddExp(a, b)` returns `a + ln 2` when `a == b`. Otherwise it takes the larger argument and returns `larger + log1p(exp(smaller - larger))`.
6. `logit(p)` returns `log1p((2p - 1) / (1 - p))` for `0.25 <= p <= 0.75`, where the distance from one half is exact. Otherwise it returns `log(p / (1 - p))`.
7. `xlogy(x, y)` returns `0` when `x == 0` and `y` is not NaN. Otherwise it returns `x * log(y)`.

### Inverse trigonometric and hyperbolic functions

1. `asin(x)` returns `atan2(x, sqrt((1 - x)(1 + x)))`. `acos(x)` returns `atan2(sqrt((1 - x)(1 + x)), x)`. The factored cosine keeps its digits next to one.
2. `asinh(x)` returns its argument for zero and for infinities. Otherwise it takes `size = |x|`. For `size > 1e9` it returns `log(size) + ln 2`. Otherwise it returns `log1p(size + size^2 / (1 + sqrt(size^2 + 1)))`. The sign of `x` is applied at the end.
3. `acosh(x)` returns NaN for `x < 1`. For `x > 1e9` it returns `log(x) + ln 2`. Otherwise, with `d = x - 1`, it returns `log1p(d + sqrt(d (d + 2)))`.
4. `atanh(x)` returns `x` at zero. It returns `+Inf` at magnitude one. Otherwise it returns `0.5 * log1p(2 size / (1 - size))`, with the sign of `x` applied.

### Remainders

1. `fmod(a, b)` works on `|a|` and `|b|`. It returns NaN when `b` is NaN or zero, or when `a` is infinite. It returns `a` when `|a| < |b|`.
2. When `|a| / |b| < 2^52`, the remainder is one fused step, `fma(-trunc(q), |b|, |a|)`, where `q = |a| / |b|`. A negative result has `|b|` added once.
3. Otherwise `longDivision` takes out the largest doubling multiple of `|b|` that is at most the rest, and repeats until the rest is below `|b|`. Each subtraction is exact, because the multiple lies within a factor of two of the rest.
4. The sign of `a` is copied onto the result.
5. `remainder(a, b)` takes the result of `fmod`. A zero result becomes zero with the sign of `b`. A nonzero result whose sign differs from `b` has `b` added once.

### Rounding

1. `roundEven(x)` forms `whole = round(x)`, which sends a tie away from zero.
2. When `|whole - x| = 0.5`, `x` lies halfway between two whole numbers. The function returns `2 * round(x / 2)`, which is the neighbour that is even. Otherwise it returns `whole`.
3. Halving and doubling are exact in binary64, so the even neighbour is exact.

### Roots, powers, and maxima

1. `sqrt(x)` returns the runtime root of `x`, and `UNDEFINED` where the runtime refuses it, which is every negative argument.
2. `power(x, p)` returns the runtime power of `x` to `p`, and `UNDEFINED` where the runtime refuses it.
3. `larger(best, next)` returns `next` when `next > best` or `next` is NaN. Otherwise it returns `best`. An undefined value is therefore never replaced by a number.
4. `logSumExp(values, start, stop)` folds `larger` over the span, starting from minus infinity. An empty span gives minus infinity. A peak that is not finite is the answer, so an infinite peak answers infinity and an undefined element answers undefined. Otherwise the result is `peak + ln(sum of exp(values - peak))`, so no exponential overflows.

## Negative Logic (Prohibited Paths)

- Do NOT compute `fmod` as `a - trunc(a / b) * b`. The product rounds, so the result is wrong for large quotients, and it is undefined for an infinite divisor. See the Grill Log.
- Do NOT use the fused step at or above `2^52`. Above `EXACT_QUOTIENT` the long division takes over.
- Do NOT compute `log1p(x)` as `log(1 + x)`. The rounding of `1 + x` moves the argument, and the ratio correction is what recovers it.
- Do NOT refuse `log` at zero or on negative input, and do NOT clamp `asin` or `acos` to `[-1, 1]`. The limits are part of the definition, and validation belongs to the calling operation.
- Do NOT select a function by dtype or by kind inside these functions. They are defined on Float64 only.
- Do NOT round a quantizer's values with `round`. A tie goes away from zero every time, so the errors of many ties add up in one direction. Quantizers use `roundEven`. See the Grill Log.
- Do NOT take a maximum with `if next > best`. A NaN is never greater, so it would vanish from the maximum. Use `larger`.
- Do NOT replace an undefined root or power with a fallback such as `0.0` or `1.0`. The number hides the broken computation. Use `sqrt` and `power`.
- Do NOT skip undefined elements in `logSumExp`. Its result must be undefined when any element of the span is.

## Edge Cases

- `log(0)`, `log2(0)`, and `log10(0)` are `-Inf`. `log(x)` for negative `x` is NaN.
- `log1p(-1)` is `-Inf`, since `1 + x` is zero and the logarithm of zero is `-Inf`.
- `expm1(-0.0)` is `-0.0`, because `exp(-0.0)` equals one and the function returns its argument.
- `xlogy(0, y)` is `0` for every `y` that is not NaN, including `y = 0` and infinite `y`.
- `logAddExp(a, a)` returns `a + ln 2`.
- `acosh(x)` is NaN for `x < 1`. `asin(x)` and `acos(x)` are NaN for `|x| > 1`.
- `atanh(1)` is `+Inf` and `atanh(-1)` is `-Inf`.
- `fmod(a, b)` returns `a` when `|a| < |b|`, including `fmod(a, +Inf)` for finite `a`.
- `fmod(a, 0)` and `fmod(Inf, b)` are NaN.
- `remainder(a, b)` returns zero with the sign of `b` when the division is exact.
- `roundEven(0.5)` is `0`, `roundEven(1.5)` is `2`, and `roundEven(2.5)` is `2`. `roundEven(-2.5)` is `-2`.
- `sqrt(-1)` and `power(-1, 0.5)` are undefined.
- `larger(1.0, NaN)` and `larger(NaN, 1.0)` are undefined.
- `logSumExp` of an empty span is `-Inf`. A span with an undefined element is undefined, and a span whose largest element is `+Inf` is `+Inf`.

## Accuracy Evidence

- [[test/Kit/PointwiseReferenceTest]] compares these functions, reached through [[src/Kit/Tensor/Ops/Math]] and [[src/Kit/Tensor/Ops/Special]], with independently computed values at relative tolerance `1e-12` on a fixed list of points. The points include points next to each function's zeros and limits.
- The test claims no bound beyond those points.

## Depth

DEPTH DEEP. Twenty-three exported functions over shared primitives: a `log1p` correction that every logarithmic function reuses, a fused remainder with a long division fallback above `2^52`, the inverse hyperbolic functions built on `log1p`, and a log-sum-exp built on `larger`. Deletion test: removing the module forces `Gamma`, `Math`, and `Special` to each restate their logarithms and remainders, and each copy would carry its own handling of the limits.

## Grill Log

- **Q:** Why do these functions live in core rather than in the tensor unit?
  **A:** Tensor kernels, losses, and distributions all need them, and core is the lowest layer they share. The tensor unit depends on core, not the reverse, so a definition placed in core can be imported by every caller without a cycle. _Rationale:_ one definition gives one set of limits and one accuracy across the package. _Rejected:_ placing them in `Kit.Tensor.Ops`, where the losses and distributions would depend upward on the tensor unit. **RESOLVED**
- **Q:** Why a fused step plus long division for the remainder, instead of `a - trunc(a / b) * b`?
  **A:** The product `trunc(a / b) * b` rounds, so the result is wrong for large quotients, and it is undefined when the divisor is infinite. The fused step computes the exact remainder while the quotient is below `2^52`. Above that bound, the long division subtracts exact multiples of the divisor. _Rationale:_ an exact result for every finite divisor. _Rejected:_ the product form. **RESOLVED**
- **Q:** Why return minus infinity at `log(0)` rather than refuse?
  **A:** These are pointwise kernels whose limits are part of their definition, so `log(0) = -Inf` is the correct value. Validation belongs to the calling operation, which knows which inputs it accepts. _Rationale:_ a refusal at the kernel would force every caller to repeat the same guard. _Rejected:_ returning an error from a kernel that has no error channel. **RESOLVED**
- **Q:** Why do quantizers use `roundEven` rather than `round`?
  **A:** `round` sends a tie away from zero. Each tie then moves its value one step in the direction of its sign, so across many quantized values the errors lean one way and the sum drifts. Sending a tie to the even neighbour splits the ties evenly between the two directions. _Rationale:_ the quantized values have no bias from ties. _Rejected:_ `round`, which leaves the drift in place. **RESOLVED**

- **Q:** Why must an undefined value win a maximum and survive a root or a power?
  **A:** A number in its place hides a broken computation. A NaN that lost a maximum would leave an ordinary number as the largest element, and a root or power that answered a number would turn a broken input into a plausible result. An undefined value therefore wins `larger` and stays through `sqrt` and `power`, so every norm, pool, loss, deviation, and log-probability that reads them is undefined exactly when an element is. _Rationale:_ one rule for the whole package. _Rejected:_ skipping undefined elements in a maximum, and the fallbacks `0.0` or `1.0`, which report a number for a broken input. **RESOLVED**

## Referenced by

- [[src/Kit/Core/Numeric/Gamma]]
- [[src/Kit/Tensor/Ops/Math]]
- [[src/Kit/Tensor/Ops/Special]]
- [[src/Kit/Tensor/Ops/SpecialExt]]
- [[src/Kit/Tensor/Ops/NumericExt]]
- [[src/Kit/Tensor/Ops/QuantSurface]]
- [[src/Kit/Nn/Layers/FunctionalSurface]]
- [[src/Kit/Nn/Layers/Compat]]
- [[src/Kit/Nn/Layers/ConvExt]]
- [[src/Kit/Nn/Layers/Functional]]
- [[src/Kit/Nn/Losses/Functional]]
- [[src/Kit/Nn/Losses/Ranking]]
- [[src/Kit/Quantization/Engine/Gptq]]
- [[src/Kit/Research/Probabilistic/Transforms]]
- [[src/Kit/Random/Sources/Sampling]]
- [[src/Kit/Apps/Retrieval/VectorStore]]
- [[src/Kit/Arch/Modalities/DiffusionRl]]
- [[src/Kit/Inference/Sampling/Sampler]]
- [[src/Kit/Nn/Layers/BatchNormOps]]
- [[src/Kit/Nn/Layers/DropoutExt]]
- [[src/Kit/Nn/Layers/FunctionalExt]]
- [[src/Kit/Nn/Layers/FunctionalFinal]]
- [[src/Kit/Nn/Layers/GridAndPool]]
- [[src/Kit/Nn/Layers/PadOps]]
- [[src/Kit/Nn/Layers/Spatial]]
- [[src/Kit/Nn/Layers/Volumetric3d]]
- [[src/Kit/Nn/State/Parametrize]]
- [[src/Kit/Nn/State/Pruning]]
- [[src/Kit/Nn/State/Utils]]
- [[src/Kit/Optim/Engine/Muon]]
- [[src/Kit/Peft/Adapters/Trainer]]
- [[src/Kit/Research/Learning/Paradigms]]
- [[src/Kit/Tensor/Compose/Combine]]
- [[src/Kit/Tensor/Ops/Access]]
- [[src/Kit/Tensor/Ops/Bitwise]]
- [[src/Kit/Tensor/Ops/CopyViews]]
- [[src/Kit/Tensor/Ops/Decomp]]
- [[src/Kit/Tensor/Ops/Eigen]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
- [[src/Kit/Tensor/Ops/FinalExt]]
- [[src/Kit/Tensor/Ops/Linalg]]
- [[src/Kit/Tensor/Ops/LinalgAdv]]
- [[src/Kit/Tensor/Ops/LinalgEx]]
- [[src/Kit/Tensor/Ops/LinalgExt]]
- [[src/Kit/Tensor/Ops/Stats]]
- [[src/Kit/Tensor/Ops/TensorOps]]
- [[src/Kit/Training/Engine/Transfer]]
- [[src/Kit/Training/Metrics/Residuals]]
- [[src/Kit/Training/Ops/Qualification]]
- [[src/Kit/Core/_MOC]]
- [[test/Kit/PointwiseReferenceTest]]
- [[test/Kit/NumericLayerTest]]
