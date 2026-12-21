---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/FunctionalOptim.pudu
---

# `Kit.Optim.Engine.FunctionalOptim`

Direct functional optimizer steps (`sgd`, `adam`, `adamw`, `adagrad`, `adamax`, `radam`, `rmsprop`) operating on parameter `Store`, gradient `Store`, and `OptimizerState` by delegating to `Kit.Optim.Engine.Optimizers`, paired with state-dictionary serialization (`OptimizerStateDict`, `stateDict`, `loadStateDict`), dynamic parameter-group registration (`addParamGroup`), and a stateful learning-rate scheduler facade (`LRScheduler`, `lrScheduler`, `schedulerStep`, `getLastLr`).

## Exports

- `OptimizerState`, `OptimizerStateDict`, `LRScheduler`
- `sgd`, `adam`, `adamw`, `adagrad`, `adamax`, `radam`, `rmsprop`
- `stateDict`, `loadStateDict`, `addParamGroup`
- `lrScheduler`, `schedulerStep`, `getLastLr`

## Grill Log

- **Q**: Why do the functional optimizer steps delegate to `Optimizers.create` and `Optimizers.apply` instead of re-implementing update math?
  **A**: Delegating preserves a single source of truth for hyperparameter validation, parameter-group assignment, and vectorized `Std.Lanes` update rules while exposing concise per-algorithm entry points.
- **Q**: How does `sgd` handle `momentum == 0.0` versus `momentum > 0.0`?
  **A**: When `momentum > 0.0` it selects `Optimizers.Momentum` so first-moment velocity buffers are updated; when `momentum == 0.0` it selects `Optimizers.Sgd` to avoid unnecessary velocity updates, while invalid values are rejected by `Optimizers.create`.
- **Q**: How are per-parameter first and second moment slots encoded inside `OptimizerStateDict.moments`?
  **A**: Each parameter slot is stored in a `Store` under `"first:<name>"` and `"second:<name>"` keys so `stateDict` and `loadStateDict` round-trip losslessly and reject malformed or mismatched slot pairs.
- **Q**: Why does `LRScheduler` hold a validated `Rates.Plan` instead of raw curve parameters?
  **A**: Reusing `Rates.Plan` ensures every curve kind is validated once via `Rates.checked` and evaluated through `Rates.rate` without duplicating schedule formulas.

## Referenced by

- [[src/Kit/Optim/README]]
