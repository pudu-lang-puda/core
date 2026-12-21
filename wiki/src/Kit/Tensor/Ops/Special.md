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

## Grill Log

- **Q**: Why separate `Special` from `Math`?
  **A**: Keeps both modules cohesive and well under 500 lines while grouping transcendental special functions cleanly.
- **Q**: How are `erf`, `erfc`, `erfinv`, `i0`, `digamma`, and `ndtr` evaluated to `< 1e-12` relative accuracy?
  **A**: `erf` uses a positive power series on `|x| <= 2` and Modified Lentz continued fraction for `erfc` on `x > 0.5`; `erfinv` uses Halley refinement with `±Inf` at `±1`; `i0` uses power series (`|x| <= 15`) and Hankel asymptotic expansion (`|x| > 15`); `digamma` shifts to `x >= 12` with 7 Bernoulli terms; `ndtr` evaluates `0.5 * erfc(-x / sqrt(2))`. _Rationale:_ full binary64 accuracy without tail cancellation. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/README]]
