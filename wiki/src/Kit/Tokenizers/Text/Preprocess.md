---
type: module
path: "@root/src/Kit/Tokenizers/Text/Preprocess.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, normalizer, pretokenizer]
---

# Preprocess

> `@Kit.Tokenizers.Text.Preprocess`: text normalizers and pre-tokenizers dispatched through const factory tables.

## Interface
- `NormalizerKind` (`Lowercase`, `Trim`, `CollapseSpace`, `ReplaceSpaceWithMeta`), `PreTokenizerKind` (`Whitespace`, `ByteLevel`, `Metaspace`, `PunctuationSplit`) — all `derives Show, Ord, Encode, Decode`.
- `normalize(kinds, text) -> Str`, `pretokenize(kind, text) -> Array[Str]`.

## Grill Log
- **Q:** How should `ByteLevel` and `Metaspace` represent word-initial spaces?
  **A:** Prefix non-initial words with `"Ġ"` for `ByteLevel` and every word with `"▁"` for `Metaspace`. _Rationale:_ preserves exact reversibility during decoding. _Rejected:_ dropping whitespace. **RESOLVED**

## Referenced by
[[src/Kit/Tokenizers/_MOC]] · [[src/Kit/Tokenizers/Pipeline/Tokenizer]]
