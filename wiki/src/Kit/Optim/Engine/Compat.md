---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/Compat.md
---

# `Kit.Optim.Engine.Compat`

Unified optimizer step and weight-averaging surface delegating to `Kit.Optim.Engine.AdvancedOpt` and `Kit.Optim.Engine.SecondOrder`, adding `sparseAdam` and composable `averagedModel` updates via `getEmaAvgFn` and `getSwaAvgFn`.

## Exports

- `SparseAdamState`, `sparseAdam`
- `AvgInput`, `AvgFn`, `AveragedModelState`
- `adadelta`, `adafactor`, `asgd`, `lbfgs`, `nadam`, `rprop`
- `averagedModel`, `getEmaAvgFn`, `getSwaAvgFn`

## Grill Log

- **Q**: Why delegate `adadelta`, `adafactor`, `asgd`, `lbfgs`, `nadam`, and `rprop` directly to `AdvancedOpt` and `SecondOrder`?
  **A**: Preserves a single source of truth for update math and state types while exposing concise entry-point names in the `Engine` tier.
- **Q**: Why does `sparseAdam` skip moment and parameter updates where the gradient is zero?
  **A**: Sparse gradient updates avoid unnecessary dense moment decay on untouched entries, matching lazy adaptive moment semantics.
- **Q**: How do `getEmaAvgFn` and `getSwaAvgFn` avoid inline function signatures?
  **A**: Both return `AvgFn`, an alias of `Kit.Core.Functions.Callback.TryMapper[AvgInput, Tensor, KitError]`, delegating directly to `AdvancedOpt.emaUpdate` and `AdvancedOpt.swaUpdate`.

## Referenced by

- [[src/Kit/Optim/README]]
