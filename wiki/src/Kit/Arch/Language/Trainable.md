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
- **Q:** Which architecture rules does the training graph honour, so that it computes the same function as inference for each trainable family (`Gpt`, `Llama`, `Mistral`, `Qwen2`, `Gemma`)?
  **A:** `Trainable.create` builds its blocks from the same `FamilySpec` that the cached inference forward reads. The training graph applies rotary positions to queries and keys, the sliding window mask (Mistral), centred or root-mean-square normalisation, normalisation weight stored as an offset from one (Gemma), embedding scale by the square root of the width (Gemma), a gated or plain feed-forward, a sigmoid or tanh-Gaussian gate, biases on the query, key, and value projections (Qwen2), and grouped key/value heads, each repeated for its query group. Tied embeddings have no separate head parameter: the head multiplies by the embedding table, so the gradient of the table is the sum of both uses. _Rationale:_ the same description drives both paths, so the two cannot disagree. _Rejected:_ a hand-written training variant per family. **RESOLVED**
- **Q:** What does `Trainable.create` refuse, and when?
  **A:** At construction it refuses families that are not causal, families with relative position bias, families without a language specification, and an odd head width with rotary positions (rotary pairs need an even width). At forward it refuses an input with more positions than `maxSeqLen`. Each refusal is a `KitError`, not a silent default. _Rationale:_ a model that cannot match inference is refused rather than trained into a different function. _Rejected:_ falling back to a Llama description for an unknown family. **RESOLVED**
- **Q:** What does `exportToInferenceStore` copy, and which heads does it support?
  **A:** It copies every trained parameter, including the query, key, and value biases, so the exported store answers the inference forward with the same weights the training run produced. It supports grouped key/value heads. _Rationale:_ a partial copy would load silently and produce different logits. _Rejected:_ exporting only the weights that have no bias. **RESOLVED**
- **Q:** Why read `FamilySpec` instead of keeping a second description for training?
  **A:** Two descriptions of one architecture drift apart, and the difference shows only as worse output, never as an error. Reading the single `FamilySpec` that the inference forward reads makes a change to one family apply to both paths at once. _Rationale:_ one source of architectural truth, verified by the serving parity suite. _Rejected:_ a parallel training table kept in step by hand. **RESOLVED**
- **Q:** Why has the tied-embedding model no separate head parameter?
  **A:** A second `lm_head` matrix would be trained and then discarded by the export, because the inference store takes the head from the embedding table. The head multiplies by the embedding table instead, so the table receives the sum of both gradients, which matches the function inference computes. _Rationale:_ no parameter exists that training could move away from the exported model. _Rejected:_ a separate head matrix copied from the embedding at construction. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]] · [[test/Kit/QualificationTest]] · [[test/Kit/ServingParityTest]]
