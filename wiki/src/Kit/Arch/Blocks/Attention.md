---
type: module
path: "@root/src/Kit/Arch/Blocks/Attention.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, attention, gqa, online-softmax]
---

# Attention (Arch)

> `@Kit.Arch.Blocks.Attention`: Grouped-Query Attention (GQA), Multi-Head Attention (MHA), causal and sliding-window masking using single-pass online softmax.

## Grill Log
- **Q:** How does GQA handle `numKvHeads < numHeads`?
  **A:** Maps each query head `h` to KV head `h / (numHeads / numKvHeads)` without duplicating KV storage in memory. _Rationale:_ zero-copy KV sharing. _Rejected:_ repeating full KV tensors before matmul. **RESOLVED**
- **Q:** Why use single-pass online softmax instead of materializing an `[qLen, kvLen]` attention matrix?
  **A:** Maintaining running `maxScore`, `expSum`, and rescaling the output accumulator in-place achieves `O(1)` extra memory per query row instead of `O(kvLen)`, scaling cleanly to long context windows while remaining bit-level accurate against two-pass softmax. _Rationale:_ memory-efficient attention without score materialization. _Rejected:_ allocating `scores` and `weights` arrays per query row. **RESOLVED**

## Referenced by
[[src/Kit/Arch/Language/Transformer]] · [[test/Kit/ArchTest]] · [[test/Kit/StressTest]]
