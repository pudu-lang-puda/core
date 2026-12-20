---
type: module
path: "@root/src/Kit/Arch/Modalities/AudioClip.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, audio, whisper, clip, multimodal]
---

# AudioClip

> `@Kit.Arch.Modalities.AudioClip`: Whisper-style audio Conv1d stem + sinusoidal encoder and CLIP dual-encoder contrastive logits.

## Grill Log
- **Q:** How does `clipLogits` score image-text alignment?
  **A:** L2-normalizes projected image and text embeddings and computes `exp(logitScale) * (imgNorm @ txtNorm^T)`. _Rationale:_ matches exact contrastive dual-encoder formulation. _Rejected:_ unnormalized dot products. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]]
