---
type: module
path: "@root/src/Kit/Arch/Blocks/Attention.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, attention, gqa]
---

# Attention (Arch)

> `@Kit.Arch.Blocks.Attention`: Grouped-Query Attention (GQA), Multi-Head Attention (MHA), causal and sliding-window masking.

## Grill Log
- **Q:** How does GQA handle `numKvHeads < numHeads`?
  **A:** Maps each query head `h` to KV head `h / (numHeads / numKvHeads)` without duplicating KV storage in memory. _Rationale:_ zero-copy KV sharing. _Rejected:_ repeating full KV tensors before matmul. **RESOLVED**

## Referenced by
[[src/Kit/Arch/Language/Transformer]] · [[test/Kit/ArchTest]]
