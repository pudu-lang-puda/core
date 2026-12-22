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

## Governance

- An undefined loss never counts as a gain and is never kept as the best loss. It counts as no gain for the patience count, and a later finite gain is still seen.
- `polynomial` and `cyclic` refuse a rate that is not finite. The refusal is an `InvalidArgument` or `ShapeMismatch` error whose message names the schedule.

## Grill Log

- **Q**: Why must an undefined loss be kept out of the best loss?
  **A**: If an undefined loss became the best, every later finite loss would compare against it and no gain would ever be seen. Treating it as no gain keeps the patience count honest, and the best loss stays a real number. _Rejected:_ treating an undefined loss as a gain, which would reset patience on a value that measures nothing. **RESOLVED**
- **Q**: Why keep `PlateauState` as an immutable value type with `plateauStep` returning a new state?
  **A**: Matches Pudu's pure value semantics and `derives Show, Eq, Encode, Decode` for deterministic checkpointing.

- **Q**: What happens to a NaN setting that reaches a range check on this page?
  **A**: It is refused. The changed checks are negated comparisons such as `!(base > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(base > 0.0)`, `!(gamma > 0.0)`, `!(power > 0.0)`, and others. **RESOLVED**

## Referenced by

- [[src/Kit/Optim/README]]
- [[test/Kit/OptimizerReferenceTest]]
- [[test/Kit/UndefinedArgumentTest]]
