---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/FunctionalOptim.pudu
---

# `Kit.Optim.Engine.FunctionalOptim`

Direct functional optimizer steps (`sgd`, `adam`, `adamw`, `adagrad`, `adamax`, `radam`, `rmsprop`) operating on parameter `Store`, gradient `Store`, and `OptimizerState` by delegating to `Kit.Optim.Engine.Optimizers`, paired with state-dictionary serialization (`OptimizerStateDict`, `stateDict`, `loadStateDict`), dynamic parameter-group registration (`addParamGroup`), and a learning-rate scheduler facade (`LRScheduler`, `lrScheduler`, `schedulerStep`, `getLastLr`) whose step answers the advanced scheduler rather than mutating one.

## Exports

- `OptimizerState`, `OptimizerStateDict`, `LRScheduler`
- `sgd`, `adam`, `adamw`, `adagrad`, `adamax`, `radam`, `rmsprop`
- `stateDict`, `loadStateDict`, `addParamGroup`
- `lrScheduler`, `schedulerStep`, `getLastLr`

## Governance

- `schedulerStep(scheduler: &LRScheduler, base: &Config) -> Fallible[(LRScheduler, Config)]` answers the advanced scheduler and the base config at the new rate. Callers pass the same base each time, so rates never drift.
- `OptimizerStateDict` carries `groupRates: Array[Float64]`, one rate per parameter group. `loadStateDict` refuses a parameter group count or a `groupRates` length that differs from the config, and restores each group's rate.

## Grill Log

- **Q**: Why do the functional optimizer steps delegate to `Optimizers.create` and `Optimizers.apply` instead of re-implementing update math?
  **A**: Delegating preserves a single source of truth for hyperparameter validation, parameter-group assignment, and vectorized `Std.Lanes` update rules while exposing concise per-algorithm entry points.
- **Q**: How does `sgd` handle `momentum == 0.0` versus `momentum > 0.0`?
  **A**: When `momentum > 0.0` it selects `Optimizers.Momentum` so first-moment velocity buffers are updated; when `momentum == 0.0` it selects `Optimizers.Sgd` to avoid unnecessary velocity updates, while invalid values are rejected by `Optimizers.create`.
- **Q**: How are per-parameter first and second moment slots encoded inside `OptimizerStateDict.moments`?
  **A**: Each parameter slot is stored in a `Store` under `"first:<name>"` and `"second:<name>"` keys so `stateDict` and `loadStateDict` round-trip losslessly and reject malformed or mismatched slot pairs.
- **Q**: Why does `LRScheduler` hold a validated `Rates.Plan` instead of raw curve parameters?
  **A**: Reusing `Rates.Plan` ensures every curve kind is validated once via `Rates.checked` and evaluated through `Rates.rate` without duplicating schedule formulas.
- **Q**: Why does `schedulerStep` take the base config instead of the config it returns?
  **A**: Passing the returned config back in would multiply the scale into itself on every call, so the rates would drift. The base keeps every step exact. _Rejected:_ updating the config in place. **RESOLVED**
- **Q**: Why store the group rates in the state dict?
  **A**: A state restored into a config with a different group count, or different group rates, would assign rates to the wrong groups. Refusing the mismatch keeps each rate with its group. _Rejected:_ restoring only the base rate. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/ModuleHooksTest]]
