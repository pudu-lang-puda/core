---
type: test
path: "@root/test/Kit/ServingParityTest.pudu"
tags: [test, arch, training, inference, parity, gradients]
---

# ServingParityTest

Fact-record tests that hold the training graph to the inference forward. Each case builds a `Trainable` model, exports its untouched weights with `exportToInferenceStore`, and compares the two paths. Tolerances are stated per case; the parity bound is `1e-9`.

## Coverage

- **Logit parity.** For each trainable family (`Gpt`, `Llama`, `Mistral`, `Qwen2`, `Gemma`), the training logits and the cached inference logits agree within `1e-9`. Further cases cover tied embeddings and grouped key/value heads, where each key/value head is repeated for its query group.
- **Gradient checks.** Recorded gradients are compared with central differences for one entry of the tied embedding table (which receives the sum of the embedding and head uses) and one entry of a query projection.
- **Sliding window.** The mask for a sliding window family (Mistral) blocks positions outside the window and nothing inside it.
- **Refusals.** Each refusal of `Trainable.create` and of its forward returns the expected `KitError`: a non-causal family, a family with relative position bias, a family without a language specification, an odd head width with rotary positions, and an input longer than `maxSeqLen`.

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Arch/Language/Trainable]]
- [[src/Kit/Arch/Language/Transformer]]
- [[src/Kit/Arch/Blocks/Rope]]
