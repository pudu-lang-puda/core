---
type: module
path: "@root/src/Kit/Peft/Adapters/Lora.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, lora, qlora]
---

# Lora (Adapters)

> `@Kit.Peft.Adapters.Lora`: LoRA and QLoRA attachment, forward pass, merge/unmerge parity, and standalone adapter save/load.

## Grill Log
- **Q:** How are `A` and `B` initialized so initial adaptation is a no-op?
  **A:** `A` is drawn from small seeded uniform weights and `B` is initialized to all zeros, so `(alpha / r) * (A @ B) == 0` at step 0. _Rationale:_ preserves pretrained outputs at fine-tuning start. _Rejected:_ random `B`. **RESOLVED**

## Referenced by
[[test/Kit/PeftDistributedTest]]
