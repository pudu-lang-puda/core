---
type: module
path: "@root/src/Kit/Inference/Sampling/Sampler.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling]
---

# Sampler

> `@Kit.Inference.Sampling.Sampler`: repetition penalty, constrained token masking, temperature, top-k, top-p nucleus filtering, and seeded multinomial sampling.

## Grill Log
- **Q:** How are structured-output token constraints applied?
  **A:** When `allowedTokens` is non-empty, logits outside `allowedTokens` are masked to `-1e30` before softmax/sampling. _Rationale:_ guarantees grammar-valid token emission. _Rejected:_ post-hoc rejection sampling. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Engine/Generator]]
