---
type: module
path: "@root/src/Kit/Inference/Cache/Prefix.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, kv-cache, prefix-cache]
---

# Prefix

> `@Kit.Inference.Cache.Prefix`: block-hashed LRU prefix cache with chained block hashes and bounded capacity eviction.

## Grill Log
- **Q:** Are partial trailing blocks inserted into the prefix cache, and how are hash collisions handled?
  **A:** Only full blocks of `blockSize` tokens are hashed and cached with parent hash chaining, and `CachedBlock` stores the exact `tokens: Array[Int]` so hits verify `hash`, `parentHash`, and `tokens` equality. _Rationale:_ prevents false prefix hits on hash collisions. _Rejected:_ hash-only equality checks or caching partial blocks. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Engine/Generator]] · [[test/Kit/InferenceTest]] · [[test/Kit/IssueRegressionTest]]
