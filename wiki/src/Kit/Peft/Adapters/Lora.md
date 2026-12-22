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

> `@Kit.Peft.Adapters.Lora`: LoRA and QLoRA attachment, forward pass, merge/unmerge parity, standalone adapter save/load (`AdapterRecord` and `Store` for Safetensors persistence), parameter accounting (`parameterStats`), and explicit-gradient cross-entropy LoRA training (`loraCrossEntropyGrad`, `accumulateLoraGrads`, `scaleLoraGrad`, `loraAdamWStep`).

## Scaling at attach

`attach` and `storeToBundle` store `adapterAlpha(config)` in each adapter, not the config's `alpha`. The rule of [[src/Kit/Peft/Config/Lora]] is therefore applied once. Every later read of `alpha / rank` in this module, in the forward pass, the merge, the gradient, and the saved record, gives the scale of that rule.

## Grill Log
- **Q:** Why is the scaling rule resolved once at attach?
  **A:** Every forward pass, merge, gradient, and saved record reads `alpha / rank` from the adapter. Storing `adapterAlpha(config)` at attach makes each of them correct for either rule, so none needs the rule. _Rejected:_ passing the rule to each function, which spreads the choice across the module. **RESOLVED**
- **Q:** How are `A` and `B` initialized so initial adaptation is a no-op?
  **A:** `A` is drawn from small seeded uniform weights and `B` is initialized to all zeros, so `(alpha / r) * (A @ B) == 0` at step 0. _Rationale:_ preserves pretrained outputs at fine-tuning start. _Rejected:_ random `B`. **RESOLVED**
- **Q:** How does `loraCrossEntropyGrad` train adapters on large-vocabulary frozen models within an 8 GB memory budget?
  **A:** It takes frozen base logits `baseLogits [T, V]` and hidden states `hidden [T, d]`, adds `(alpha / r) * ((hidden @ A) @ B)`, computes row-wise stabilized softmax NLL, and computes exact analytical `dB = scale * (Z^T @ dLogits)` and `dA = hidden^T @ (scale * (dLogits @ B^T))` using `Linalg.matmulT` without materializing `B^T` or recording a full-model tape over frozen weights. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(record.alpha > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(record.alpha > 0.0)`. **RESOLVED**

## Referenced by
[[test/Kit/PeftDistributedTest]] · [[test/Kit/TrainingDevTest]] · [[tools/TrainSmolLm2Lora]] · [[src/Kit/Peft/Adapters/Decomposed]] · [[test/Kit/PreferenceAdapterTest]] · [[src/Kit/Serving/Models/Catalog]]
