---
type: module
path: "@root/src/Kit/Inference/Config/Generation.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, config]
---

# Generation (Config)

> `@Kit.Inference.Config.Generation`: `DecodeStrategy` and `GenerationConfig` for autoregressive decoding.

## Grill Log
- **Q:** Does `Kit.Inference` depend on `Kit.Training`?
  **A:** No; `units.toml` forbids it so inference deploys without pulling in training or optimizers. _Rationale:_ minimal runtime footprint. _Rejected:_ importing training utilities. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Schemas/Generation]] · [[src/Kit/Inference/Sampling/Sampler]] · [[src/Kit/Inference/Engine/Generator]]
