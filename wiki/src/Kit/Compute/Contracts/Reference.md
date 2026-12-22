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
- `checkRotation(input, posOffset)`: rotation needs rank 3, an even head width, and a non-negative offset.
- `checkAttention(q, k, v, pastLen)`: attention needs rank 3, `k` and `v` of equal shape, equal head widths, key heads that divide query heads, and a non-negative `pastLen`.
- Both checks refuse shape problems with `ShapeMismatch`. A negative position is refused with `InvalidArgument`.

## Grill Log

- **Q:** Why place reference `rope` and `sdpaCausal` in `Kit.Compute.Contracts.Reference`?
  **A:** Resolved — Both `Kit.Cpu` and `Kit.Metal` (isolated Layer-3 units) need identical reference semantics for fallback and parity without duplicating code or depending on Layer-9 `Kit.Arch`.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Cpu/Backend/Cpu]]
- [[src/Kit/Metal/Backend/Metal]]
