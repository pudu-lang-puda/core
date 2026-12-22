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
- `byteSymbols(text) -> Str` writes every UTF-8 byte of `text` as its printable symbol. `symbolBytes() -> Map[Str, Int]` is the inverse table: the byte that each printable symbol stands for.
- `bytesToUnicode(bytes) -> Fallible[Str]` and `unicodeToBytes(text) -> Fallible[Array[Int]]` convert between bytes and symbol text. `unicodeToBytes` reads the inverse table from `symbolBytes`.

## Grill Log
- **Q:** How should `ByteLevel` and `Metaspace` represent word-initial spaces?
  **A:** Prefix non-initial words with `"Ġ"` for `ByteLevel` and every word with `"▁"` for `Metaspace`. _Rationale:_ preserves exact reversibility during decoding. _Rejected:_ dropping whitespace. **RESOLVED**
- **Q:** Why are the byte symbols exposed as a table and a function?
  **A:** The byte-to-symbol and symbol-to-byte directions must stay exact inverses, so both read one base table. _Rationale:_ byte-level decoding and encoding share one definition. _Rejected:_ a second table for decoding. **RESOLVED**

## Referenced by
[[src/Kit/Tokenizers/_MOC]] · [[src/Kit/Tokenizers/Pipeline/Tokenizer]]
