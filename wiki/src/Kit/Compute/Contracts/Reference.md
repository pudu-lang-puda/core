---
type: module
unit: compute
tier: Contracts
module: Kit.Compute.Contracts.Reference
tags: [module, compute, reference, attention, rope]
---

# Kit.Compute.Contracts.Reference

Shared CPU reference implementations for split-half RoPE and online-softmax causal Grouped-Query Attention (GQA) used by Layer-3 compute backends.

## Contract

- `rope(input, posOffset, theta)`: applies split-half rotary position embeddings to `[seqLen, heads, headDim]`.
- `sdpaCausal(q, k, v, pastLen, causal)`: executes online-softmax scaled dot-product attention with causal masking and GQA head sharing.

## Grill Log

- **Q:** Why place reference `rope` and `sdpaCausal` in `Kit.Compute.Contracts.Reference`?
  **A:** Resolved — Both `Kit.Cpu` and `Kit.Metal` (isolated Layer-3 units) need identical reference semantics for fallback and parity without duplicating code or depending on Layer-9 `Kit.Arch`.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Cpu/Backend/Cpu]]
- [[src/Kit/Metal/Backend/Metal]]
