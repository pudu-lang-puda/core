---
type: module
path: "@root/src/Kit/Tokenizers/Pipeline/Published.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, pipeline, published, control-tokens]
aliases: [Published, Kit.Tokenizers.Pipeline.Published]
---

# Published

> `@Kit.Tokenizers.Pipeline.Published`: a tokenizer that reproduces a published file.

## Purpose

Text is cut at added tokens. Each part between them is normalized and split into words, and the lexicon encodes the words. Added tokens are recognised only in parts marked as control, so words written by a user never become the tokens that structure a conversation.

## Interface

### Signatures

```pudu
export type AddedToken = { id: Int, content: Str, special: Bool, normalized: Bool, takesLeft: Bool, takesRight: Bool }
export type Splitter = fn(Array[Str], Bool) -> Array[Str]
export type Published = { lexicon: Lexicon, added: Array[AddedToken], normalize: Transform[Str], split: Splitter, join: Mapper[Array[Str], Str], spell: Mapper[Str, Array[Int]], before: Array[Int], after: Array[Int] }
export type Part = { text: Str, control: Bool }

export fn encode(tokenizer: &Published, text: Str, framed: Bool) -> Array[Int]
export fn encodeParts(tokenizer: &Published, parts: &Array[Part]) -> Array[Int]
export fn decode(tokenizer: &Published, ids: &Array[Int], plain: Bool) -> Fallible[Str]
export fn idOf(tokenizer: &Published, token: Str) -> Option[Int]
export fn tokenText(tokenizer: &Published, id: Int) -> Option[Str]
export fn spelling(tokenizer: &Published) -> Array[Array[Int]]
export fn size(tokenizer: &Published) -> Int
```

### Governance

- `encode` reads added tokens wherever they occur in the text. `encodeParts` reads them only in control parts.
- `framed` adds the IDs that the file places before and after a text.
- `decode` with `plain` leaves out special tokens.
- `spell` is the file's decoder applied to one token inside a text, and it gives the bytes that the token adds.
- `spelling` gives those bytes for every ID. Added tokens and unused IDs add none.
- `size` is one more than the highest ID.

### Linkage

- **Requires:** [[src/Kit/Tokenizers/Models/Subword]] (`Lexicon`), [[src/Kit/Tokenizers/Text/Unicode]], `Std.Json`, `Std.Text`, `Kit.Core.Functions.Callback`.
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Chat]], [[src/Kit/Tokenizers/Pipeline/Reader]], [[src/Kit/Tokenizers/Pipeline/Steps]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why cut added tokens before splitting words?
  **A:** A special token must survive as one token and must not be split by the word rules. _Rationale:_ the file's added tokens are matched on the raw text. _Rejected:_ matching added tokens after splitting. **RESOLVED**
- **Q:** Why are added tokens ignored outside control parts?
  **A:** Text typed by a user then cannot end a turn or open one. _Rationale:_ structure comes only from parts the caller marks as control. _Rejected:_ reading every token everywhere. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Chat]]
- [[src/Kit/Tokenizers/Pipeline/Reader]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[test/Kit/TokenizerFileTest]]
- [[src/Kit/Serving/Models/Catalog]]
