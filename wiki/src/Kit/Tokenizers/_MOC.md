---
type: moc
path: "@root/src/Kit/Tokenizers"
tags: [moc, tokenizers]
---

# Tokenizers unit

Layer 6 tokenization pipeline in four tiers: Text, Models, Schemas, Pipeline.

- [[Text/Preprocess]]: Normalizers and pre-tokenizers dispatched via const factory tables.
- [[Models/Subword]]: BPE, WordPiece, and Unigram Viterbi subword encoders and decoders.
- [[Schemas/Spec]]: Dedicated validation schema for `VocabSpec`.
- [[Pipeline/Tokenizer]]: Full tokenizer pipeline with batching, padding, truncation, and JSON serialization.
