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
- **Q:** Are partial trailing blocks inserted into the prefix cache?
  **A:** No; only full blocks of `blockSize` tokens are hashed and cached with parent hash chaining. _Rationale:_ guarantees exact prefix-block reuse across requests. _Rejected:_ caching partial blocks. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Engine/Generator]] · [[test/Kit/InferenceTest]]
