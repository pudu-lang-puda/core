---
type: module
path: "@root/src/Kit/Tokenizers/Text/Bytewise.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tokenizers, text, bytes, decode]
aliases: [Bytewise, Kit.Tokenizers.Text.Bytewise]
---

# Bytewise

> `@Kit.Tokenizers.Text.Bytewise`: bytes back to text, with a replacement character for every part that is not text.

## Purpose

Decoding a byte-level model can produce byte sequences that are not valid text. `lossyText` keeps every valid character and writes one replacement character for each broken part.

## Interface

### Signatures

```pudu
export const REPLACEMENT: Str = "�"

export fn lossyText(octets: &Array[Int]) -> Str
```

### Governance

- A broken character becomes exactly one replacement character.
- Valid text is kept as it is.

### Linkage

- **Requires:** `Std.Option`.
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Steps]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why replace a broken part rather than refuse the decode?
  **A:** A decode of bytes that do not form text still yields text, with one visible mark per broken part. _Rationale:_ the answer keeps every valid character and marks each gap. _Rejected:_ refusing the decode. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[test/Kit/TokenizerFileTest]]
