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
  **A:** Draft proposes `k` tokens; target runs one batched forward pass over all `k` draft tokens; every prefix token matching target argmax is accepted, followed by the first target correction token, stopping immediately when `eosTokenId` is emitted. _Rationale:_ mathematically lossless acceleration with EOS parity across `generate`, `beamSearch`, and `speculativeDecode`. _Rejected:_ unverified draft emission or ignoring `eosTokenId`. **RESOLVED**
- **Q:** How does `beamSearch` handle beams that emit `eosTokenId` before `maxNewTokens`?
  **A:** Completed beams are moved to a `finished` pool rather than expanded further, and the final best sequence is chosen across both `finished` and `active` beams. _Rationale:_ prevents post-EOS token pollution while comparing finished and open hypotheses fairly. _Rejected:_ continuing to expand EOS-terminated beams. **RESOLVED**

## Referenced by
[[test/Kit/InferenceTest]] · [[test/Kit/IssueRegressionTest]]
