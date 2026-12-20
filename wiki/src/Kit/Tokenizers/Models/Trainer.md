---
type: module
path: "@root/src/Kit/Tokenizers/Models/Trainer.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, bpe, trainer]
---

# Trainer (Tokenizers)

> `@Kit.Tokenizers.Models.Trainer`: Deterministic Byte-Pair Encoding (BPE) vocabulary and merge-table trainer from raw text corpora.

## Grill Log
- **Q:** How does `trainBpe` break ties between adjacent symbol pairs with identical corpus frequency?
  **A:** Lexicographically by `(left, right)` pair order so training is 100% deterministic across runs and platforms without relying on hash map iteration order. _Rationale:_ reproducible tokenizer training. _Rejected:_ arbitrary map iteration order. **RESOLVED**

## Referenced by
[[test/Kit/DataTokenizersTest]] · [[test/Kit/StressTest]]
