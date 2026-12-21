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

## Referenced by

- [[src/Kit/Optim/README]]
