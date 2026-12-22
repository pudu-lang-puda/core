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

## Grill Log

- **Q**: Why does `adafactorStep` store `rowVar [rows]` and `colVar [cols]` instead of a `[rows, cols]` second-moment matrix?
  **A**: Reduces optimizer memory from $O(RC)$ to $O(R + C)$ for large 2D weight matrices while reconstructing $\hat{V}_{rc} = R_r C_c / \bar{R}$.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(decay >= 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(decay >= 0.0)`, `!(decay <= 1.0)`. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/UndefinedArgumentTest]]
