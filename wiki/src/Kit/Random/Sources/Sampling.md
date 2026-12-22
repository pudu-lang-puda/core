---
type: module
path: "@root/src/Kit/Random/Sources/Sampling.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, random, sources, sampling, distributions]
aliases: [Sampling, one-parameter-samplers]
---

# Sampling

> `@Kit.Random.Sources.Sampling`: draws from the Bernoulli, binomial, geometric, and Poisson laws, each with one parameter, and refuses every parameter outside its domain.

## Purpose

Gives the one-parameter discrete laws an exact draw from a `Stream`. Each sampler takes a stream and a parameter and answers the drawn value with the next stream. A bad parameter stops at the draw: a NaN or an out-of-domain value is refused and never becomes a plausible sample.

## Interface

### Signatures

```pudu
export type Sampler = fn(&Stream, Float64) -> Drawn[Float64]

export fn bernoulli(stream: &Stream, p: Float64) -> Drawn[Float64]
export fn binomial(stream: &Stream, trials: Int, p: Float64) -> Drawn[Float64]
export fn geometric(stream: &Stream, p: Float64) -> Drawn[Float64]
export fn poisson(stream: &Stream, rate: Float64) -> Drawn[Float64]
export fn gamma(stream: &Stream, shape: Float64) -> Drawn[Float64]
export fn beta(stream: &Stream, first: Float64, second: Float64) -> Drawn[Float64]
```

### Governance

- `Sampler` is the common shape of a one-parameter draw. `Kit.Tensor.Ops.FinalCompat` passes these functions to its per-element draw.
- `gamma` draws with shape and rate one and refuses a shape that is not positive and finite. A shape below one is drawn through the next higher shape.
- `beta` is the share that one gamma draw has of the sum of two, and falls back to a Bernoulli draw by the odds when both gamma draws vanish.
- `REJECTION_RATE` is ten. Poisson draws below it count arrivals, and draws from it on use transformed rejection.
- Every sampler refuses its parameter with `InvalidArgument`. A refused draw answers no stream.

### Linkage

- **Requires:** `Std.Math.Float` (imported as `F`), `Std.Option`, `Kit.Core.Errors.Error` (`Fallible`), `Kit.Core.Numeric.Elementary` (`log`, `log1p`), `Kit.Core.Numeric.Gamma` (`logGamma`), `Kit.Random.Sources.Stream` (`Drawn`, `Stream`, and the uniform draw).
- **Consumed by:** `Kit.Tensor.Ops.FinalCompat`, which draws Bernoulli, binomial, Poisson, and geometric tensors through these samplers.

## Algorithm

1. `bernoulli(p)`: refuse unless `p` lies in `[0, 1]`. Draw one uniform value and answer one when it is below `p`, else zero.
2. `binomial(trials, p)`: refuse negative `trials` and an out-of-range `p`. Draw one uniform value per trial, count the values below `p`, and answer the count.
3. `geometric(p)`: refuse unless `p` lies in `(0, 1]`. Draw one uniform value `u`. When `p` is one, answer one. Otherwise answer `floor(log1p(-u) / log1p(-p)) + 1`.
4. `poisson(rate)`: refuse unless `rate` is finite and not negative.
   - Below `REJECTION_RATE`: multiply uniform values until the product falls to `e^-rate` or below. Each factor but the last counts one arrival, and the count is the answer.
   - From `REJECTION_RATE` on: transformed rejection with a squeeze. A candidate `k` comes from a hat over the mass function. The squeeze accepts at once when it can, and otherwise the candidate is accepted when a log-scale test against `logGamma(k + 1)` passes. Candidates below zero are rejected.

## Negative Logic (Prohibited Paths)

- Do NOT accept a NaN parameter in any sampler. Every check is written so that NaN fails it.
- Do NOT answer a Poisson draw for an infinite rate. The rate must be finite.
- Do NOT draw a binomial count with negative trials. The trial count is checked before any draw.
- Do NOT use the counting method at or above the rejection rate. The count would take time proportional to the rate.

## Edge Cases

- `poisson` at rate zero answers zero, because the first product is already at or below `e^0 = 1`.
- `geometric` at probability one answers one without a logarithm, since the ratio has no finite denominator there.
- `binomial` with zero trials answers zero and returns the stream advanced by no draws.
- A probability of exactly zero or one is valid for `bernoulli` and `binomial`, and answers the certain outcome.

## Depth

DEPTH DEEP. Four samplers with one shared refusal pattern, and a switch between two Poisson methods at the rejection rate.

## Grill Log

- **Q:** Why count arrivals below a rate of ten, and use rejection from there on?
  **A:** Counting takes time proportional to the rate, so it stops being cheap as the rate grows. Transformed rejection answers in a bounded number of tries from a rate of ten on. _Rationale:_ one method for each range where it is fast and exact. _Rejected:_ one method at every rate, which would be slow for large rates. **RESOLVED**
- **Q:** How is a NaN parameter kept out of a draw?
  **A:** Every check tests the accepted range in the positive form, for example `p >= 0.0 && p <= 1.0`, or `!(p > 0.0 && p <= 1.0)`, so a NaN fails the test and the call is refused. _Rationale:_ a NaN compares false to everything, so the positive form cannot pass it. _Rejected:_ testing for NaN separately, which would have to cover each sampler. **RESOLVED**
- **Q:** Why does geometric answer one when the probability is one?
  **A:** The inversion formula divides by `log1p(-p)`, which is zero at one. The first success is certain at that probability, so one is the answer. _Rationale:_ the exact value, with no division by zero. _Rejected:_ a numerical limit. **RESOLVED**
- **Q:** Does a sampler change the stream when it refuses a parameter?
  **A:** No. A refused draw returns an error and no stream, so the caller keeps the stream it had. _Rationale:_ a refused draw consumes nothing from the sequence. _Rejected:_ advancing the stream before the check. **RESOLVED**

## Variants

- Rejected: a single Poisson method. Counting is exact but slow at large rates, and rejection alone is a poor choice for small rates.

## Referenced by

- [[src/Kit/Random/_MOC]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
