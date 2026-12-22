---
type: module
path: "@root/src/Kit/Tokenizers/Models/Subword.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, bpe, wordpiece, unigram]
---

# Subword

> `@Kit.Tokenizers.Models.Subword`: BPE, WordPiece, and Unigram Viterbi subword encoders and decoders.

## Interface
- `ModelKind` (`Bpe`, `WordPiece`, `Unigram`), `VocabSpec`, `MergePair` (`derives Show, Ord, Encode, Decode`).
- `Traits` (`wholeFirst`, `byteFallback`, `fuseUnknown`, `endSuffix`, `longestWord`) and the constant `PLAIN`, which has no special treatment and words of up to a hundred characters.
- `Lexicon`, a vocabulary indexed for encoding, built by `lexicon(spec, traits)`.
- `encodeWith(words, piece) -> Array[Int]`, `encodeAtomic(words, piece) -> Array[Int]`, which answers a named special token as itself.
- `encodePiece(spec, piece) -> Array[Int]`, `decodeIds(spec, ids) -> Str`, `tokenToId(spec, token) -> Option[Int]`, `idToToken(spec, id) -> Option[Str]`, `byteToken(value) -> Str`.

## Governance
- `lexicon` indexes the spec once. Where a token occurs twice, the lower ID encodes it.
- BPE merges take the lowest-ranked pair first, then the leftmost place. The candidates are kept in a heap.
- An unknown character scores ten below the worst token.

## Grill Log
- **Q:** How does `ModelKind` dispatch encoding?
  **A:** Const factory table `ENCODERS: Map[ModelKind, Encoder]` mapping `Bpe`, `WordPiece`, and `Unigram` to their algorithms, each taking the indexed `Lexicon`. _Rationale:_ obeys the Kind factory law, and the index is built once rather than per call. _Rejected:_ match ladder, and re-indexing the spec for every piece. **RESOLVED**

## Referenced by
[[src/Kit/Tokenizers/_MOC]] · [[src/Kit/Tokenizers/Schemas/Spec]] · [[src/Kit/Tokenizers/Pipeline/Tokenizer]] · [[src/Kit/Tokenizers/Pipeline/Published]] · [[src/Kit/Tokenizers/Pipeline/Reader]] · [[test/Kit/TokenizerFileTest]]
