---
type: module
unit: optim
tier: Schedule
source: src/Kit/Optim/Schedule/Advanced.pudu
---

# `Kit.Optim.Schedule.Advanced`

Advanced learning-rate schedules complementing `Kit.Optim.Schedule.Rates`: multi-step, polynomial decay, OneCycle, cosine annealing with warm restarts, triangular cyclic LR, linear decay, and stateful `ReduceLROnPlateau`.

## Exports

- `PlateauState`
- `multiStep`, `polynomial`, `oneCycle`, `cosineWarmRestarts`, `cyclic`, `linearDecay`
- `plateauCreate`, `plateauStep`

## Grill Log

- **Q**: Why keep `PlateauState` as an immutable value type with `plateauStep` returning a new state?
  **A**: Matches Pudu's pure value semantics and `derives Show, Eq, Encode, Decode` for deterministic checkpointing.

## Referenced by

- [[src/Kit/Optim/README]]
