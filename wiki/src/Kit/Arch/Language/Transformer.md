---
type: module
path: "@root/src/Kit/Arch/Language/Transformer.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, transformer, llm]
---

# Transformer

> `@Kit.Arch.Language.Transformer`: unified Transformer implementation covering GPT, Llama, Mistral, Qwen2, Gemma, BERT, and T5 via family spec table.

## Grill Log
- **Q:** How are family-specific behaviors (SwiGLU vs GeGLU vs GELU, Gemma `1+w` RMSNorm, `sqrt(d)` embedding scale, QKV bias, sliding window, bidirectional BERT) selected?
  **A:** One const factory table `FAMILY_SPECS: Map[ArchFamily, FamilySpec]` keyed by `ArchFamily`. _Rationale:_ zero condition ladders and single source of architectural truth. _Rejected:_ scattered `if family == ...` checks. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]]
