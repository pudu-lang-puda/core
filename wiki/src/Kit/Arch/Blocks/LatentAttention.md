---
type: module
path: "@root/src/Kit/Arch/Blocks/LatentAttention.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, mla, attention, kv-compression]
---

# LatentAttention (Arch)

> `@Kit.Arch.Blocks.LatentAttention`: Multi-Head Latent Attention (MLA) with low-rank KV compression, decoupled RoPE positional keys, and compressed latent KV caching.

## Grill Log
- **Q:** How does MLA compress KV cache memory without breaking Rotary Positional Embeddings?
  **A:** Projects input hidden states into a shared low-rank KV latent `c_kv` (`[seqLen, kvLoraRank]`) and a separate small decoupled positional key stream `k_rope` (`[seqLen, 1, ropeHeadDim]`). Only `(c_kv, k_rope)` is cached across decode steps, while multi-head content keys `k_nope = c_kv @ wUk` and values `v = c_kv @ wUv` are reconstructed on the fly and concatenated with `k_rope` before online-softmax attention. _Rationale:_ slashes KV cache footprint while preserving full multi-head expressivity. _Rejected:_ applying RoPE directly inside the compressed latent. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]]
