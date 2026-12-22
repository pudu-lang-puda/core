---
type: test
path: "@root/test/Kit/RandomDrawTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, random, sampling, distributions, deterministic]
---

# RandomDrawTest

Qualification suite for the seeded samplers. Every sampler must reproduce the mean and spread of the law it claims to follow, and must refuse a parameter outside its domain. The file holds one suite, `RandomDraw`, with one test case, "samplers follow their laws". That case passes when a `Rules` schema of four rules accepts the collected facts.

## Principle

Each sampler is drawn from the fixed seed `20`, with `6000` draws per law. A sample passes when its sample mean and sample variance lie within a stated number of standard errors of the law's mean and variance. The seed is fixed, so a passing sample passes on every run.

Each law is one record of type `Law`: a name, the sample, the expected mean and variance, and the excess kurtosis. The excess kurtosis sets how far a sample variance may stray, because a heavy-tailed law has a noisier variance estimate.

## Laws

| Law | Mean | Variance |
| --- | ---- | -------- |
| Bernoulli at 0.3 | 0.3 | 0.21 |
| Binomial of 12 trials at 0.4 | 4.8 | 2.88 |
| Poisson at rate 2.5 | 2.5 | 2.5 |
| Poisson at rate 10, the change of method | 10 | 10 |
| Poisson at rate 400 | 400 | 400 |
| Poisson at rate zero | 0 | 0 |
| Geometric at 0.25 | 4 | 12 |
| Geometric at probability one | 1 | 0 |
| Cauchy, the share of draws inside its quartiles | 0.5 | 0.25 |
| Logarithm of a log-normal at mean 0.5 and spread 1.5 | 0.5 | 2.25 |
| `rand` and `randLike` | 0.5 | 1/12 |
| `randn` and `randnLike` | 0 | 1 |
| `randintLike` and `random` over `-2..4` | 0.5 | 35/12 |

## Refusals

`refusals` runs ten calls that must be refused. Each one is a parameter outside its domain:

| Call | Refusal |
| ---- | ------- |
| Bernoulli with an undefined probability | Refused. |
| Binomial with a probability above one | Refused. |
| Binomial with negative trials | Refused. |
| Poisson with an undefined rate | Refused. |
| Poisson with an infinite rate | Refused. |
| Geometric with a success that never comes, probability zero | Refused. |
| Geometric with an undefined success | Refused. |
| Cauchy with an undefined width | Refused. |
| Log-normal with an undefined spread | Refused. |
| `random` over an empty range | Refused. |

## Tolerance

A sample's mean may stray from the law's mean by `4.5` standard errors, the standard error being the square root of the variance over the count. A sample's variance may stray by `4.5` times the law's variance times the square root of `(excess + 2) / count`, plus a margin of `0.2%` of the variance. The numbers are wide enough that a correct sampler passes at the fixed seed, and narrow enough that a wrong mean or spread fails.

## Rules

The rules are built by `Rules.schema` over the `DrawFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `strays` | `strays` | Every sample has the mean and variance of its law. |
| `accepted` | `accepted` | Every parameter outside the domain is refused. |
| `repeats` | `repeats` | The same stream draws the same sample. |
| `advances` | `advances` | The stream a draw answers continues the sequence. |

## Diagnostic

Each stray sample and each refusal that was answered is written to the error stream as one line that names the law or the call. A sample that failed outright reports its failure message.

## Scope

- The suite reaches the samplers through [[src/Kit/Tensor/Ops/FinalCompat]], the uniform and normal draws through [[src/Kit/Tensor/Ops/CastsAndMeta]], [[src/Kit/Tensor/Construct/Factories]], and [[src/Kit/Tensor/Ops/CopyViews]], and the stream through [[src/Kit/Random/Sources/Stream]].
- The one-parameter samplers themselves are in [[src/Kit/Random/Sources/Sampling]].

## Grill Log

- **Q:** Why fixed seed and a stated number of standard errors, rather than a fixed tolerance?
  **A:** The standard error shrinks with the count, and the excess kurtosis changes the variance's spread, so a single fixed tolerance would be too loose for some laws and too tight for others. A fixed seed makes the result repeat exactly. _Rationale:_ a correct sampler passes every run at this seed, and a wrong one fails. _Rejected:_ a random seed, which would make the outcome vary. **RESOLVED**
- **Q:** Why check that the same stream repeats and that the next stream continues?
  **A:** A sampler that ignored the stream would still have the right moments. Repeating and continuing check that the state is threaded: the same stream gives the same sample, and the next stream gives a new one. _Rationale:_ reproducibility is part of the contract of a seeded source. _Rejected:_ checking the moments alone. **RESOLVED**
- **Q:** Why is the Poisson rate of ten tested separately?
  **A:** Ten is the rate where the sampler changes method. Testing it on both sides of the change catches a seam between the two methods. _Rationale:_ the boundary is where a mistake is likely. _Rejected:_ testing only one rate. **RESOLVED**
- **Q:** Does an accepted parameter count as a failure?
  **A:** Yes, in the `accepted` rule. A call that answers a value instead of a refusal is listed. _Rationale:_ a bad parameter must stop at the draw. _Rejected:_ allowing any answer. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Random/Sources/Sampling]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
