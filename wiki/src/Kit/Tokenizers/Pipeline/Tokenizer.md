---
type: module
path: "@root/src/Kit/Tokenizers/Pipeline/Tokenizer.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, pipeline]
---

# Tokenizer

> `@Kit.Tokenizers.Pipeline.Tokenizer`: end-to-end tokenizer pipeline with padding, truncation, batching, and JSON serialization.

## Interface
- `Encoding`, `BatchOptions`, `Tokenizer` (`derives Show, Ord, Encode, Decode`).
- `create(...)`, `encode(tok, text, opts)`, `encodeBatch(tok, texts, opts)`, `decode(tok, ids, skipSpecial)`.
- Each `encode` call indexes the vocabulary with `Subword.lexicon(spec, Subword.PLAIN)` and encodes each word with `Subword.encodeAtomic`, so a named special token is answered as itself.

## Grill Log
- **Q:** Should `encodeBatch` pad to the longest sequence in the batch when `padToMax` is false?
  **A:** When `padToMax` is true and `maxLength > 0`, pad to `maxLength`; otherwise pad to the longest sequence in the batch so every batch forms a rectangular tensor. _Rationale:_ direct tensor batching. _Rejected:_ ragged unpadded batches. **RESOLVED**

## Referenced by
[[src/Kit/Tokenizers/_MOC]] · [[test/Kit/DataTokenizersTest]]
