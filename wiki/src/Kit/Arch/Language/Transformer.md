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

## Contract

- `familySpec(family) -> Fallible[FamilySpec]` returns the rules of a family from the table. A family without language model rules, such as a vision family, is refused with `UnsupportedOperation`. There is no fallback to another family's rules.
- `enforceContext(config: &ModelConfig, pastLen: Int, seqLen: Int) -> Fallible[()]` refuses an empty token list, and a context longer than `maxSeqLen` with `OutOfBounds`. Forward passes and the KV cache apply it, so a context past `maxSeqLen` is refused in one call and through caches.
- A family with query, key, and value biases (Qwen2) reads them from the store. A missing bias is refused, and `initWeights` draws them.
- A family without rotary positions (Gpt, Bert) adds the learned table `pos_embed.weight`, shape `[maxSeqLen, hiddenSize]`, to the token embeddings. Rows are indexed by absolute position, so cached decoding continues where the prefill stopped. `initWeights` draws the table, and a store without it is refused.
- T5 has no entry in the family table and is refused, because the shared forward pass applies no relative position bias. `t5RelativeBucket` stays available for callers that compute the bias themselves.
- `FamilySpec` has no `relativePosBias` field.

## Grill Log
- **Q:** How are family-specific behaviors (SwiGLU vs GeGLU vs GELU, Gemma `1+w` RMSNorm, `sqrt(d)` embedding scale, QKV bias, sliding window, bidirectional BERT) selected?
  **A:** One const factory table `FAMILY_SPECS: Map[ArchFamily, FamilySpec]` keyed by `ArchFamily`. _Rationale:_ zero condition ladders and single source of architectural truth. _Rejected:_ scattered `if family == ...` checks. **RESOLVED**
- **Q:** Why expose `forwardHidden` and `forwardLastLogits` alongside `forward`?
  **A:** During prompt prefill, projecting every intermediate prompt token through a 49,152-row vocabulary head wastes `seqLen - 1` large matrix products; `forwardHidden` populates KV caches without `lm_head` and `forwardLastLogits` projects only the final token `[1, hiddenSize]` via zero-copy `Linalg.matmulT`. **RESOLVED**
- **Q:** Why no fallback when a family has no language model rules?
  **A:** An image or audio family that runs under another family's rules answers logits that mean nothing. _Rationale:_ a refusal keeps every answer tied to the rules of its own family. _Rejected:_ the language default spec. **RESOLVED**
- **Q:** Why does a family without rotary positions get a learned table?
  **A:** Gpt and Bert apply no rotation in attention, so a repeated token would carry no position signal. A table indexed by absolute position gives each position its own embedding, and cached decoding reads the same rows the full pass reads. _Rejected:_ rotary positions for families trained without them. **RESOLVED**
- **Q:** Why refuse T5?
  **A:** Without its relative bias the model cannot tell positions apart. T5 has no entry in the family table, and the shared forward pass applies no relative position bias. _Rejected:_ a learned table in place of the relative bias. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]] · [[test/Kit/FamilyRulesTest]] · [[test/Kit/PositionTest]]
- **Q:** What does `familySpec` answer for a family with no language specification, and what does it read for a plain feed-forward family?
  **A:** `familySpec(family)` answers a `Result`. A family that has no language specification is refused with `UnsupportedOperation`; it no longer answers the Llama rules. A plain feed-forward family (no gated MLP) does not read `mlp.up`, so a checkpoint without that weight loads. Initial normalisation weights are zero for a family that stores them as an offset from one (Gemma), so the first forward pass is the identity normalisation. _Rationale:_ an unknown family must never be run with another family's rules, and the stored convention must match the initial value. _Rejected:_ a default family for unknown inputs. **RESOLVED**

## Referenced by
[[src/Kit/Arch/Language/Trainable]] · [[test/Kit/ArchTest]]
