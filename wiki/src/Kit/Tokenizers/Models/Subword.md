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
- `ModelKind` (`Bpe`, `WordPiece`, `Unigram`), `VocabSpec` (`derives Show, Ord, Encode, Decode`).
- `encodePiece(spec, piece) -> Array[Int]`, `decodeIds(spec, ids) -> Str`, `tokenToId(spec, token) -> Option[Int]`, `idToToken(spec, id) -> Option[Str]`.

## Grill Log
- **Q:** How does `ModelKind` dispatch encoding?
  **A:** Const factory table `ENCODERS: Map[ModelKind, PieceEncoder]` mapping `Bpe`, `WordPiece`, and `Unigram` to their algorithms. _Rationale:_ obeys the Kind factory law. _Rejected:_ match ladder. **RESOLVED**

## Referenced by
[[src/Kit/Tokenizers/_MOC]] · [[src/Kit/Tokenizers/Schemas/Spec]] · [[src/Kit/Tokenizers/Pipeline/Tokenizer]]
