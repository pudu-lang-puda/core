---
type: module
path: "@root/src/Kit/Inference/Schemas/Generation.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, schemas]
---

# Generation (Schemas)

> `@Kit.Inference.Schemas.Generation`: dedicated validation schema for `GenerationConfig`.

## Grill Log
- **Q:** What bounds guard `GenerationConfig`?
  **A:** `maxNewTokens >= 1`, `temperature >= 0.0`, `topK >= 0`, `topP` in `(0.0, 1.0]`, `repetitionPenalty >= 1.0`, `beamWidth >= 1`. _Rationale:_ prevents degenerate sampling distributions. _Rejected:_ unchecked sampling params. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Engine/Generator]]
