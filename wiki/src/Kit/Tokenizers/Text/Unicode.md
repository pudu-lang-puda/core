---
type: module
path: "@root/src/Kit/Tokenizers/Text/Unicode.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, text, unicode, character-classes]
aliases: [Unicode, Kit.Tokenizers.Text.Unicode]
---

# Unicode

> `@Kit.Tokenizers.Text.Unicode`: character classes of the Unicode 14.0 tables, as sorted ranges of code points.

## Purpose

Every class is a flat array of inclusive `[first, last]` pairs in rising order. Membership is a binary search over those pairs, so a class costs no more than its ranges.

## Interface

### Signatures

```pudu
export type CharClass = Letter | Number | Mark | Punctuation | Control | Word | Ideograph | Space

export fn rangesOf(class_: CharClass) -> Array[Int]
export fn within(ranges: &Array[Int], code: Int) -> Bool
export fn isIn(class_: CharClass, letter: Char) -> Bool
```

### Governance

- A class with no table answers an empty range list, so nothing is in it.
- `within` answers `false` for any code outside every range.

### Linkage

- **Requires:** `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`.
- **Consumed by:** [[src/Kit/Tokenizers/Text/Composition]], [[src/Kit/Tokenizers/Text/Segments]], [[src/Kit/Tokenizers/Pipeline/Published]], [[src/Kit/Tokenizers/Pipeline/Steps]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why store classes as ranges rather than sets of code points?
  **A:** The tables cover large blocks, so ranges stay small and lookups stay logarithmic. _Rationale:_ one sorted array answers membership for every class. _Rejected:_ a set per class. **RESOLVED**
- **Q:** Why is the ideograph class separate from letters?
  **A:** Published tokenizers set ideographs apart as single words, so they need their own class. _Rationale:_ the splitter reads the class directly. _Rejected:_ treating ideographs as letters. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Text/Composition]]
- [[src/Kit/Tokenizers/Text/Segments]]
- [[src/Kit/Tokenizers/Pipeline/Published]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[test/Kit/TokenizerFileTest]]
