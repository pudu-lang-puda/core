---
type: module
path: "@root/src/Kit/Tokenizers/Pipeline/Reader.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, pipeline, reader, json]
aliases: [Reader, Kit.Tokenizers.Pipeline.Reader]
---

# Reader

> `@Kit.Tokenizers.Pipeline.Reader`: builds a tokenizer from the common JSON tokenizer file.

## Purpose

Reads the vocabulary, merges, added tokens, normalizers, pre-tokenizer, and post-processor of one JSON file into a `Published` tokenizer. Anything the file names that this package cannot reproduce is refused with the name of the part.

## Interface

### Signatures

```pudu
export fn load(path: Str) -> Fallible[Published]
export fn parse(text: Str) -> Fallible[Published]
```

### Governance

- A file that cannot be read is refused with `IoFailure`, naming the path.
- Text that is not JSON is refused with `CorruptArtifact`.
- A model, post-processor, or component with no counterpart is refused by name.
- Vocabulary IDs beyond the sanity limit are taken for damage and refused with `CorruptArtifact`.
- Merges are read as lists of two or as one text with a space between.

### Linkage

- **Requires:** [[src/Kit/Tokenizers/Models/Subword]] (`Lexicon`, `MergePair`, `ModelKind`, `VocabSpec`), [[src/Kit/Tokenizers/Pipeline/Published]], [[src/Kit/Tokenizers/Pipeline/Steps]], `Std.Io`, `Std.Json`, `Std.Math.Float`.
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Chat]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why does a damaged vocabulary fail at read time?
  **A:** A broken ID would otherwise appear later as a wrong token in a model's input. _Rationale:_ the file is checked once, when it is loaded. _Rejected:_ checking tokens at each encode. **RESOLVED**
- **Q:** Why are post-processors read into before and after frames?
  **A:** A post-processor only adds IDs around the text, so the frame is the whole of its effect. _Rationale:_ encoding then adds the frame without a second pass. _Rejected:_ interpreting each post-processor at encode time. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Published]]
- [[test/Kit/TokenizerFileTest]]
