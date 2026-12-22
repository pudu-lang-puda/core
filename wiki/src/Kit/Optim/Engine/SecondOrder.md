---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/SecondOrder.pudu
---

# `Kit.Optim.Engine.SecondOrder`

Two-loop recursion L-BFGS quasi-Newton optimizer, Polyak-Ruppert Averaged SGD (`asgdStep`), and functional `lambdaLr` / `multiplicativeLr` schedulers.

## Exports

- `LbfgsState`, `AsgdState`
- `lbfgsInit`, `lbfgsStep`, `asgdStep`
- `lambdaLr`, `multiplicativeLr`

## Governance

- `asgdStep` first shrinks the parameter by `1 - lambd * eta`, then moves against the gradient by `eta`.
- `lr` must be finite and positive; `lambd`, `alpha`, and `t0` must be finite and non-negative. Any other value is refused with `InvalidArgument`.
- `lbfgsStep` refuses a state whose tensors have another shape than the parameter. The refusal is an `InvalidArgument` or `ShapeMismatch` error whose message names the shape.

## Grill Log

- **Q**: How does `lbfgsStep` maintain positive-definite curvature updates?
  **A**: Only appends `(s_k, y_k)` to the bounded history when the curvature condition $s_k^\top y_k > 10^{-12}$ holds.
- **Q**: Why shrink the parameter before the gradient step in `asgdStep`?
  **A**: The decay term is the averaging weight of the current iterate, so it applies to the parameter first and the gradient step then moves it. _Rationale:_ this is the order of the averaged update. _Rejected:_ applying the gradient first, which would decay the gradient step as well. **RESOLVED**
- **Q**: Why refuse a non-finite or negative `alpha` and `t0`?
  **A**: Both enter the averaging schedule as exponents and counts, so a non-finite or negative value leaves the update undefined. Refusing it at entry keeps every step defined. _Rejected:_ clamping the values silently. **RESOLVED**

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(lr > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(lr > 0.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/OptimizerReferenceTest]]
- [[test/Kit/TrainingSemanticsTest]]
- [[test/Kit/UndefinedArgumentTest]]
