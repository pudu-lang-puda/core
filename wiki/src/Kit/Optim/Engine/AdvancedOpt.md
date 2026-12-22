---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/AdvancedOpt.pudu
---

# `Kit.Optim.Engine.AdvancedOpt`

Additional adaptive and memory-efficient optimizers plus parameter averaging: `adadeltaStep`, `nadamStep`, `rpropStep`, factored `adafactorStep`, `swaUpdate`, and `emaUpdate`.

## Exports

- `AdadeltaState`, `NAdamState`, `RpropState`, `AdafactorState`
- `adadeltaStep`, `nadamStep`, `rpropStep`, `adafactorStep`
- `swaUpdate`, `emaUpdate`

## Governance

- `adadeltaStep` refuses `lr` unless it is finite and above 0, `rho` outside `[0, 1)`, and `eps` unless it is finite and above 0.
- `nadamStep` refuses `lr` unless it is finite and above 0, `beta1` and `beta2` outside `[0, 1)`, `eps` unless it is finite and above 0, and `weightDecay` unless it is finite and not negative.
- `rpropStep` refuses `etaMinus` unless `0 < etaMinus < 1`, `etaPlus` unless `1 < etaPlus`, and steps unless `0 <= minStep <= maxStep`.
- `adafactorStep` refuses `lr` unless it is finite and above 0, `beta2` outside `(0, 1)`, and `eps` unless it is finite and above 0.
- Each refusal is an `InvalidArgument` or `ShapeMismatch` error whose message names the setting.

## Grill Log

- **Q**: Why does `adafactorStep` store `rowVar [rows]` and `colVar [cols]` instead of a `[rows, cols]` second-moment matrix?
  **A**: Reduces optimizer memory from $O(RC)$ to $O(R + C)$ for large 2D weight matrices while reconstructing $\hat{V}_{rc} = R_r C_c / \bar{R}$.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(decay >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(decay >= 0.0)`, `!(decay <= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/OptimizerReferenceTest]]
- [[test/Kit/UndefinedArgumentTest]]
