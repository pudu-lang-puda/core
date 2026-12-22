---
type: module
path: "@root/src/Kit/Tokenizers/Text/Composition.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, text, unicode, normalization]
aliases: [Composition, Kit.Tokenizers.Text.Composition]
---

# Composition

> `@Kit.Tokenizers.Text.Composition`: canonical decomposition and composition of Unicode 14.0 text.

## Purpose

`decompose` takes characters apart as far as the tables allow and sorts the marks on each base by their class. `compose` then joins every base with its marks where a single character exists. Syllables of the Hangul block follow arithmetic and need no table.

## Interface

### Signatures

```pudu
export type Forms = { apart: Map[Int, (Int, Int)], joined: Map[(Int, Int), Int] }

export fn forms() -> Forms
export fn decompose(tables: &Forms, text: Str) -> Str
export fn compose(tables: &Forms, text: Str) -> Str
```

### Governance

- A mark joins its base only when no mark of the same or a higher class stands between them.
- Compatibility signs are left as they are; only canonical forms are composed.

### Linkage

- **Requires:** `Std.Map`, `Std.Option`, `Std.Text`, [[src/Kit/Tokenizers/Text/Unicode]].
- **Consumed by:** [[src/Kit/Tokenizers/Pipeline/Steps]], [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why decompose before composing rather than composing directly?
  **A:** Composition is only well defined on a fully decomposed, class-ordered sequence. _Rationale:_ one order makes the join rule local. _Rejected:_ composing text as written. **RESOLVED**
- **Q:** Why compute Hangul syllables instead of tabulating them?
  **A:** The syllable block is regular, so arithmetic is exact and needs no table. _Rationale:_ a smaller table with the same answers. _Rejected:_ a table of every syllable. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[src/Kit/Tokenizers/Pipeline/Steps]]
- [[test/Kit/TokenizerFileTest]]
