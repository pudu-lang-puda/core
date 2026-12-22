---
type: module
path: "@root/src/Kit/Tokenizers/Pipeline/Steps.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, pipeline, normalizer, splitter, joiner]
aliases: [Steps, Kit.Tokenizers.Pipeline.Steps]
---

# Steps

> `@Kit.Tokenizers.Pipeline.Steps`: the normalizers, splitters, and joiners that a tokenizer file can name.

## Purpose

Each table is keyed by the component's name as the file writes it. A component, or a setting of one, that has no exact counterpart here is refused by name. A tokenizer that is nearly right would feed a model wrong tokens without any error, so refusal is the only answer for an unknown step.

## Interface

### Signatures

```pudu
export type Weave = Transform[Array[Str]]

export fn normalizer(node: &Json) -> Fallible[Transform[Str]]
export fn splitter(node: &Json) -> Fallible[Splitter]
export fn joiner(node: &Json) -> Fallible[Mapper[Array[Str], Str]]
export fn speller(node: &Json) -> Mapper[Str, Array[Int]]
export fn kindOf(node: &Json) -> Str
export fn flattened(node: &Json, inner: Str) -> Array[Json]
export fn fieldOf(node: &Json, name: Str) -> Json
export fn textAt(node: &Json, name: Str, absent: Str) -> Str
export fn flagAt(node: &Json, name: Str, absent: Bool) -> Bool
export fn unsupported[T](what: Str, name: Str) -> Fallible[T]
```

### Governance

- An unknown component is refused with `UnsupportedOperation`, and the message names it.
- `flattened` lays out sequences inside sequences as one list.
- A missing field reads as null, and `textAt` and `flagAt` then answer the given default.
- `speller` gives the bytes that one token adds inside a text, by the same steps that join tokens. Steps that act only on the start of a text do not apply there. Byte-level symbols are read back to bytes, and a token that is not made of symbols stands for its own bytes.
- Literal patterns are read only where the component takes one. Expressions are refused elsewhere.

### Linkage

- **Requires:** [[src/Kit/Tokenizers/Pipeline/Published]] (`Splitter`), [[src/Kit/Tokenizers/Text/Bytewise]], [[src/Kit/Tokenizers/Text/Composition]], [[src/Kit/Tokenizers/Text/Preprocess]], [[src/Kit/Tokenizers/Text/Segments]], [[src/Kit/Tokenizers/Text/Unicode]], `Std.Json`, `Std.Bytes`.
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Reader]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why refuse an unknown component rather than substitute a close one?
  **A:** A substituted step changes the tokens without any error. _Rationale:_ the reader's contract is an exact reproduction or a named refusal. _Rejected:_ a nearest-match fallback. **RESOLVED**
- **Q:** Why are tables keyed by name instead of by a closed type?
  **A:** The names are the file's own vocabulary, and an unknown name is data to refuse, not a value the code can represent. _Rationale:_ a closed type would hide the refusal in a parse error. _Rejected:_ mapping file names to a closed enum. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Reader]]
- [[test/Kit/TokenizerFileTest]]
