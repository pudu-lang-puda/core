---
type: module
unit: optim
tier: Schedule
source: src/Kit/Optim/Schedule/Compat.pudu
---

# `Kit.Optim.Schedule.Compat`

Unified record-configured learning-rate schedule surface delegating to `Kit.Optim.Schedule.Rates` and `Kit.Optim.Schedule.Advanced`, plus composable `ChainedScheduler`, `SequentialLR`, and `SWALR` annealing.

## Exports

- `StepSchedule`
- `ChainedScheduler`, `chainedLr`
- `SequentialLR`, `sequentialLr`
- `ConstantLR`, `constantLr`
- `LinearLR`, `linearLr`
- `StepLR`, `stepLr`
- `MultiStepLR`, `multiStepLr`
- `ExponentialLR`, `exponentialLr`
- `CosineAnnealingLR`, `cosineAnnealingLr`
- `CosineAnnealingWarmRestarts`, `cosineAnnealingWarmRestarts`
- `CyclicLR`, `cyclicLr`
- `OneCycleLR`, `oneCycleLr`
- `PolynomialLR`, `polynomialLr`
- `ReduceLROnPlateau`, `reduceLrOnPlateau`, `reduceLrOnPlateauInit`
- `SWALR`, `swaLr`

## Grill Log

- **Q**: Why represent each schedule as a typed configuration record paired with a pure evaluation function instead of duplicating schedule formulas?
  **A**: Keeps schedule parameters serializable (`Show`, `Ord`, `Encode`, `Decode`) while delegating numerical evaluation directly to `Rates` and `Advanced` with zero duplicated math.
- **Q**: How do `ChainedScheduler` and `SequentialLR` compose arbitrary schedules without inline function types?
  **A**: Both store `Array[StepSchedule]`, where `StepSchedule` is an alias of `Kit.Core.Functions.Callback.TryBiMapper[Float64, Int, Float64, KitError]`, passing the current base learning rate and step index through each stage.

## Referenced by

- [[src/Kit/Optim/README]]
