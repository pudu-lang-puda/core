---
type: module
path: "@root/src/Kit/Inference/Sampling/Pattern.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling, pattern, expression]
---

# Pattern

> `@Kit.Inference.Sampling.Pattern`: a set of texts, built by hand or read from a regular expression.

## Purpose

A pattern is a tree of empty texts, character ranges, sequences, choices, and counted repeats. `parse` reads the common expression forms into that tree, and refuses the forms that have no meaning for a set of whole texts. The tree is the input to [[src/Kit/Inference/Sampling/Automaton]], which turns it into a byte table.

## Interface

### Signatures

```pudu
export type Pattern = Empty | Letters(Array[(Int, Int)]) | Follow(Array[Pattern]) | Either(Array[Pattern]) | Repeat(Pattern, Int, Int)
export type Ranges = Array[(Int, Int)]
export const HIGHEST: Int = 1114111

export fn parse(expression: Str) -> Fallible[Pattern]
export fn exactly(text: Str) -> Pattern
export fn maybe(pattern: Pattern) -> Pattern
export fn others(ranges: &Ranges) -> Ranges
export fn tidy(ranges: &Ranges) -> Ranges
```

### Governance

- `Letters` matches one character from ranges of code points. No ranges match nothing.
- `Repeat` takes a least and a most count; a negative most has no limit. Counts above 10000 are refused.
- `parse` supports characters, `.`, bracket classes with ranges and negation, the escapes `\d \w \s \D \W \S`, the control letters, `\xHH` and `\uHHHH`, groups, `|`, and the repeats `*`, `+`, `?`, and `{least,most}`.
- `parse` refuses anchors, look-around, back references, lazy repeats, and a repeat of a repeat, each with `InvalidArgument` and the position of the fault.
- `tidy` returns ranges in rising order with meeting or overlapping ranges joined. `others` returns the complement up to `HIGHEST`.

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Std.Option`, `Std.Text`.
- **Consumed by:** [[src/Kit/Inference/Sampling/Automaton]], [[src/Kit/Inference/Sampling/Shape]], [[src/Kit/Inference/Sampling/Guide]], [[test/Kit/GuidedGenerationTest]].

## Grill Log

- **Q:** Why does the expression reader refuse anchors and look-around rather than ignore them?
  **A:** A set of whole texts has no meaning for an anchor, and an ignored anchor would widen the set silently. _Rationale:_ the reader's contract is an exact reading or a named refusal. _Rejected:_ dropping unsupported syntax. **RESOLVED**
- **Q:** Why is a count above 10000 refused?
  **A:** The count multiplies the states of the automaton, so an unbounded count would exhaust the state limit without a clear cause. _Rationale:_ the refusal names the bound. _Rejected:_ silent clamping. **RESOLVED**

## Referenced by

- [[src/Kit/Inference/_MOC]]
- [[src/Kit/Inference/Sampling/Automaton]]
- [[src/Kit/Inference/Sampling/Shape]]
- [[src/Kit/Inference/Sampling/Guide]]
- [[test/Kit/GuidedGenerationTest]]
