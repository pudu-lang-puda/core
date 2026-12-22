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

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(base > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(base > 0.0)`, `!(gamma > 0.0)`, `!(power > 0.0)`, and others. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/UndefinedArgumentTest]]
