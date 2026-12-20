---
type: module
path: "@root/src/Kit/Training/Callbacks/Hooks.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, callbacks, early-stopping]
---

# Hooks

> `@Kit.Training.Callbacks.Hooks`: per-epoch metric logs and early stopping state machine.

## Grill Log
- **Q:** When does `checkEarlyStop` trigger?
  **A:** When `patience > 0` and validation loss fails to improve by at least `minDelta` for `patience` consecutive epochs. _Rationale:_ standard early stopping contract. _Rejected:_ stopping on first plateau. **RESOLVED**

## Referenced by
[[src/Kit/Training/Engine/Trainer]] · [[test/Kit/TrainingTest]]
