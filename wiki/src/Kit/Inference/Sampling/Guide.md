---
type: module
path: "@root/src/Kit/Inference/Sampling/Guide.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling, guide, tokens]
---

# Guide

> `@Kit.Inference.Sampling.Guide`: the tokens that keep a text within a pattern, step by step.

## Purpose

A guide holds a place in an automaton, a vocabulary ordered by bytes, and the end token. At each step `permitted` lists the tokens after which the text can still be completed. The end token is listed only where the text is complete. `advance` moves the guide past a chosen token. Allowed tokens are remembered per state, so a repeated state is not searched again.

## Interface

### Signatures

```pudu
export type Guide = { table: Automaton, lexis: Lexis, state: Int, ended: Bool, known: Map[Int, Array[Int]] }
export type Permitted = { guide: Guide, tokens: Array[Int] }

export fn start(pattern: &Pattern, spelling: &Array[Array[Int]], end: Int) -> Fallible[Guide]
export fn permitted(guide: &Guide) -> Fallible[Permitted]
export fn advance(guide: &Guide, token: Int) -> Fallible[Guide]
export fn isComplete(guide: &Guide) -> Bool
```

### Governance

- `start` refuses an end token outside the vocabulary, and a token whose bytes are outside 0 to 255, with `InvalidArgument`.
- A token without bytes is never permitted. The end token is not treated as spelled text.
- `permitted` refuses a guide whose text has ended, with `InvalidArgument`.
- `permitted` refuses a state where no token of the vocabulary can go on, with `UnsupportedOperation`.
- `advance` refuses a token that is not permitted, with `InvalidArgument`.
- `advance` on the end token marks the guide ended.

### Linkage

- **Requires:** [[src/Kit/Inference/Sampling/Automaton]], [[src/Kit/Inference/Sampling/Pattern]], `Kit.Core.Errors.Error`, `Std.Option`, `Std.Text`.
- **Consumed by:** [[src/Kit/Inference/Engine/Generator]], [[test/Kit/GuidedGenerationTest]].

## Grill Log

- **Q:** Why order the vocabulary by its bytes?
  **A:** Neighbours then share their beginnings, so the bytes of a shared beginning are followed once. _Rationale:_ the module comment states that tokens are ordered so that neighbours share their beginnings. _Rejected:_ following every token from the start state. **RESOLVED**
- **Q:** Why is the end token permitted only at accepting states?
  **A:** The end token ends a text exactly where the text is complete. _Rationale:_ a text cannot stop part way through the pattern. _Rejected:_ permitting the end token everywhere. **RESOLVED**

## Referenced by

- [[src/Kit/Inference/_MOC]]
- [[src/Kit/Inference/Engine/Generator]]
- [[test/Kit/GuidedGenerationTest]]
