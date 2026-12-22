---
type: module
path: "@root/src/Kit/Inference/Sampling/Automaton.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling, automaton, bytes]
---

# Automaton

> `@Kit.Inference.Sampling.Automaton`: a pattern as a table of states over bytes.

## Purpose

Tokens can end inside a character, so matching goes byte by byte. The pattern's character ranges are spelled as UTF-8 byte sequences and linked into a network of nodes. The network is then compiled into states by subset construction over byte columns. States that no text can finish from are removed, so each table entry is a single question: whether a next state exists.

## Interface

### Signatures

```pudu
export type Automaton = { classes: Array[Int], width: Int, moves: Array[Int], accepting: Array[Bool] }

export fn compile(pattern: &Pattern) -> Fallible[Automaton]
export fn step(table: &Automaton, state: Int, octet: Int) -> Int
export fn follow(table: &Automaton, state: Int, octets: &Array[Int]) -> Int
export fn matches(table: &Automaton, octets: &Array[Int]) -> Bool
export fn spelled(low: Int, high: Int) -> Array[Array[(Int, Int)]]
```

### Governance

- The start is state zero, and minus one is no state.
- `classes` maps each byte to a column. Bytes that no range tells apart share a column.
- `compile` refuses a pattern that matches no text with `InvalidArgument`.
- `compile` refuses a pattern that needs more than 50000 states, or more than 400000 nodes, with `ResourceExhausted`.
- `spelled` covers the characters from `low` to `high` with byte sequences, excluding surrogates.

### Linkage

- **Requires:** [[src/Kit/Inference/Sampling/Pattern]], `Kit.Core.Errors.Error`, `Std.Option`.
- **Consumed by:** [[src/Kit/Inference/Sampling/Guide]], [[src/Kit/Inference/Sampling/Shape]], [[test/Kit/GuidedGenerationTest]].

## Grill Log

- **Q:** Why match byte by byte rather than character by character?
  **A:** A token may end inside a character, so the state after a token has to be kept at byte resolution. _Rationale:_ the module comment states that tokens can end inside a character. _Rejected:_ matching decoded characters only. **RESOLVED**
- **Q:** Why are states that no text can finish from removed?
  **A:** A table entry then answers only whether a next state exists, with no dead ends to follow. _Rationale:_ the permitted tokens are read from the table without further search. _Rejected:_ keeping dead states and checking them per token. **RESOLVED**

## Referenced by

- [[src/Kit/Inference/_MOC]]
- [[src/Kit/Inference/Sampling/Guide]]
- [[test/Kit/GuidedGenerationTest]]
