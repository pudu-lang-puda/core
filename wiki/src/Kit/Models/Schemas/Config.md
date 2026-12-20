---
type: module
path: "@root/src/Kit/Models/Schemas/Config.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, schemas]
---

# Config (Models Schemas)

> `@Kit.Models.Schemas.Config`: dedicated validation schema for `ModelConfig`.

## Grill Log
- **Q:** What structural invariants does `modelConfigSchema` enforce?
  **A:** Positive `vocabSize`, `hiddenSize`, `numLayers`, `numHeads`, `numKvHeads`, `maxSeqLen`, `rmsNormEps`, `hiddenSize % numHeads == 0`, and `numHeads % numKvHeads == 0` (GQA divisibility). _Rationale:_ catches invalid transformer configs before parameter allocation. _Rejected:_ runtime shape crashes. **RESOLVED**

## Referenced by
[[src/Kit/Models/Checkpoint/State]] · [[test/Kit/ModelInfraTest]]
