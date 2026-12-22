---
type: moc
path: "@root/src/Kit/Tokenizers"
tags: [moc, tokenizers]
---

# Tokenizers unit

Layer 6 tokenization pipeline in four tiers: Text, Models, Schemas, Pipeline.

- [[Text/Preprocess]]: Normalizers and pre-tokenizers dispatched via const factory tables.
- [[Text/Unicode]]: Character classes of the Unicode tables as sorted ranges.
- [[Text/Composition]]: Canonical decomposition and composition, with Hangul syllables by arithmetic.
- [[Text/Segments]]: Published word-split rules scanned without losing a character.
- [[Text/Bytewise]]: Bytes back to text, with one replacement character per broken part.
- [[Models/Subword]]: BPE, WordPiece, and Unigram Viterbi subword encoders and decoders.
- [[Schemas/Spec]]: Dedicated validation schema for `VocabSpec`.
- [[Pipeline/Tokenizer]]: Full tokenizer pipeline with batching, padding, truncation, and JSON serialization.
- [[Pipeline/Published]]: Tokenizer that reproduces a published file, with control parts for conversation markers.
- [[Pipeline/Steps]]: Normalizer, splitter, and joiner components a tokenizer file may name, refused by name when unknown.
- [[Pipeline/Reader]]: Builds a published tokenizer from the common JSON tokenizer file.
- [[Pipeline/Chat]]: Conversations in the turn markers that chat models read, with typed markers kept as text.
