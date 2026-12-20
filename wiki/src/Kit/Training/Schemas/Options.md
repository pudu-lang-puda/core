---
type: module
path: "@root/src/Kit/Training/Schemas/Options.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, schemas]
---

# Options (Training Schemas)

> `@Kit.Training.Schemas.Options`: dedicated validation schema for `TrainerConfig`.

## Grill Log
- **Q:** What bounds guard `TrainerConfig`?
  **A:** `epochs >= 1`, `gradAccumSteps >= 1`, `earlyStopPatience >= 0`, `earlyStopMinDelta >= 0.0`. _Rationale:_ prevents silent zero-step runs. _Rejected:_ unchecked configs. **RESOLVED**

## Referenced by
[[src/Kit/Training/Engine/Trainer]]
