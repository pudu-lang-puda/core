---
type: module
path: "@root/src/Kit/Tokenizers/Text/Segments.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, text, segments, pre-tokenizer]
aliases: [Segments, Kit.Tokenizers.Text.Segments]
---

# Segments

> `@Kit.Tokenizers.Text.Segments`: splitting text into words without losing a character.

## Purpose

Published byte-level models describe their word splits as one expression that tries alternatives in order. `Classic`, `Triples`, and `Singles` are scanners that find exactly those alternatives, so their pieces joined give the text back. Pieces are cut as `Cut` records, and a `Behavior` decides what becomes of the text a delimiter matched.

## Interface

### Signatures

```pudu
export type SplitRule = Classic | Triples | Singles
export type Behavior = Removed | Isolated | Contiguous | MergedWithPrevious | MergedWithNext
export type Cut = { text: Str, matched: Bool }

export fn ruleFor(expression: Str) -> Option[SplitRule]
export fn words(rule: SplitRule, text: Str) -> Array[Str]
export fn cutsBy(text: Str, matches: Gate[Char], single: Bool) -> Array[Cut]
export fn cutsAt(text: Str, delimiter: Str) -> Array[Cut]
export fn joined(behavior: Behavior, cuts: &Array[Cut]) -> Array[Str]
```

### Governance

- `ruleFor` answers only the published expressions. Any other expression is absent, and the reader refuses it by name.
- `Classic` keeps numbers whole. `Triples` cuts numbers after three digits and `Singles` after one. Both let a word take one leading sign and keep line ends together.
- Joining the pieces of `words` gives back the text exactly.

### Linkage

- **Requires:** `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`, `Std.Text`, `Kit.Core.Functions.Callback` (`Gate`), [[src/Kit/Tokenizers/Text/Unicode]].
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Steps]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why scan for the published expressions instead of running a general pattern engine?
  **A:** Each published expression has a fixed shape, so a scanner reproduces it exactly without a pattern dependency. _Rationale:_ the output must match the file's model. _Rejected:_ interpreting arbitrary patterns. **RESOLVED**
- **Q:** Why is an unknown expression refused rather than approximated?
  **A:** A near-match splits words differently and feeds the model wrong tokens without any error. _Rationale:_ refusal by name is the only safe answer. _Rejected:_ a closest-rule fallback. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[test/Kit/TokenizerFileTest]]
