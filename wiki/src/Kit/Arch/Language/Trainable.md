---
type: module
path: "@root/src/Kit/Arch/Language/Trainable.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, transformer, autograd, training]
---

# Trainable (Arch)

> `@Kit.Arch.Language.Trainable`: Autograd-differentiable causal Transformer language model (`Module`) with pre-RMSNorm, causal multi-head self-attention, SwiGLU MLP, and LM head.

## Grill Log
- **Q:** Why keep a separate differentiable `Trainable` module alongside the KV-cached `Transformer` inference forward?
  **A:** `Transformer.forward` is specialized for incremental KV-cache decoding and family-specific inference switches with zero tape overhead, whereas `Trainable.create` builds a standard `Kit.Nn.Modules.Module.Module` whose every operation (embedding lookup, RMSNorm, causal masked self-attention, SwiGLU MLP, residual additions, LM head) executes on the autograd `Tape`, enabling end-to-end training with `Kit.Training.Engine.Trainer` and `Kit.Optim.Engine.Optimizers`. _Rationale:_ clean separation between zero-overhead cached inference and full reverse-mode training. _Rejected:_ threading optional autograd tapes through the cached inference kernel. **RESOLVED**
- **Q:** How is causal masking applied on the autograd tape?
  **A:** `causalMask(seqLen)` constructs a constant `[1, 1, seqLen, seqLen]` upper-triangular `-1e9` tensor added to scaled attention logits before `Functions.softmax`, zeroing future attention weights and their gradients cleanly. _Rationale:_ exact causal masking using standard recorded tensor ops. _Rejected:_ slicing attention rows in a loop on the tape. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]] · [[test/Kit/QualificationTest]]
