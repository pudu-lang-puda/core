---
type: module
path: "@root/src/Kit/Inference/Engine/Generator.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, generation, speculative, beam-search]
---

# Generator

> `@Kit.Inference.Engine.Generator`: prefill + incremental KV-cache decode, streaming callbacks, cancellation, beam search, and speculative decoding.

## Grill Log
- **Q:** How does speculative decoding preserve exact target model distribution in greedy mode?
  **A:** Draft proposes `k` tokens; target runs one batched forward pass over all `k` draft tokens; every prefix token matching target argmax is accepted, followed by the first target correction token. _Rationale:_ mathematically lossless acceleration. _Rejected:_ unverified draft emission. **RESOLVED**

## Referenced by
[[test/Kit/InferenceTest]]
