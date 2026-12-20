---
type: module
path: "@root/src/Kit/Peft/Config/Lora.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, lora, config]
---

# Lora (Config)

> `@Kit.Peft.Config.Lora`: `LoraConfig` with rank `r`, scaling `alpha`, target suffixes, and base freeze toggle.

## Grill Log
- **Q:** What is the effective LoRA scaling factor?
  **A:** `alpha / r`. _Rationale:_ standard rank-invariant scaling. _Rejected:_ unscaled `A @ B`. **RESOLVED**

## Referenced by
[[src/Kit/Peft/Schemas/Lora]] · [[src/Kit/Peft/Adapters/Lora]]
