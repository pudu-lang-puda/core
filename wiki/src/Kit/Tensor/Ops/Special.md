---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/Special.pudu
---

# `Kit.Tensor.Ops.Special`

Special mathematical functions dispatched through `const` kind-keyed factory tables (`SPECIAL_UNARY`, `SPECIAL_BINARY`).

## Exports

- `SpecialUnary` (`Erf`, `Erfc`, `Erfinv`, `Lgamma`, `Digamma`, `I0`, `Sinc`, `Logit`, `Expit`, `Ndtr`)
- `SpecialBinary` (`Logaddexp`, `Logaddexp2`, `Xlogy`)
- `specialUnary`, `specialBinary`

## Delegation

- `Erf`, `Erfc`, `Erfinv`, and `Ndtr` call the scalar functions of [[src/Kit/Core/Numeric/ErrorFunction]]. This module only lifts those scalar calls across elements.

## Requires

- `Kit.Core.Numeric.Gamma`: `logGamma`, for `Lgamma`, and `digamma`, for `Digamma`.
- `Kit.Core.Numeric.Elementary`: `logit`, for `Logit`; `logAddExp`, for `Logaddexp` and `Logaddexp2`; and `xlogy`, for `Xlogy`.

## Grill Log

- **Q**: Why separate `Special` from `Math`?
  **A**: Keeps both modules cohesive and well under 500 lines while grouping transcendental special functions cleanly.
- **Q**: How are `erf`, `erfc`, `erfinv`, `i0`, `digamma`, and `ndtr` evaluated to `< 1e-12` relative accuracy?
  **A**: `erf`, `erfc`, `erfinv`, and `ndtr` delegate to [[src/Kit/Core/Numeric/ErrorFunction]], which uses rational approximations on five ranges for `erf` and `erfc` and Halley refinement for `erfinv`; `ndtr` evaluates `0.5 * erfc(-x / sqrt(2))` through that module. `i0` uses power series (`|x| <= 15`) and Hankel asymptotic expansion (`|x| > 15`); `digamma` shifts to `x >= 12` with 7 Bernoulli terms. _Rationale:_ one shared error function with full binary64 accuracy and no tail cancellation. _Rejected:_ a series and continued fraction inside this module, which needs far more terms near `x = 0.5` than a fixed budget allows. **RESOLVED**
- **Q**: Why do `Lgamma`, `Digamma`, `Logit`, and the log-sum-exp kinds read the core modules?
  **A**: Those formulas have one definition in `Kit.Core.Numeric.Gamma` and `Kit.Core.Numeric.Elementary`, with their limits and their digits near zeros handled there. This module lifts them across elements. _Rationale:_ the tensor, the distributions, and the losses share one formula. _Rejected:_ the local copies, which lost digits near the zeros. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
- [[src/Kit/Core/Numeric/ErrorFunction]]
- [[src/Kit/Core/Numeric/Gamma]]
- [[src/Kit/Core/Numeric/Elementary]]
- [[test/Kit/PointwiseReferenceTest]]
