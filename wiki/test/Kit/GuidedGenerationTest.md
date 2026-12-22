---
type: test
path: "@root/test/Kit/GuidedGenerationTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, inference, sampling, guided, pattern, schema]
---

# GuidedGenerationTest

Qualification suite for guided generation. Generated text must stay within an expression or a JSON schema, whatever the model prefers, and what cannot be guaranteed must be refused by name. The file holds one suite, `GuidedGeneration`, with one test case, "generation stays within its pattern". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name, and a result that is true when the claim holds. Expected token IDs and texts are written out in the test. A claim that fails outright is reported with its failure message. Each call that must be refused returns an error whose kind and message name the cause.

## Claims

| Group | Claims |
| ----- | ------ |
| Token mask | Only tokens that can still finish start a text; tokens may cross the parts of an expression; counts are kept; the end is permitted where the text is complete; a class can be inverted; part of a character is permitted where the character is; a complete text offers only its end |
| Schemas | An object keeps its order, needs, and limits; leading optional members leave no comma behind; numbers follow the JSON form; a text pattern applies before quoting; a text pattern without anchors matches anywhere; references, choices, and lists of types; a map has any names and one kind of value; array counts |
| Integer ranges | Ranges over both signs; ranges within one length; a least integer; a least negative integer; a most integer |
| Bytes | Characters at the edges of every byte length are found exactly where a range has them |
| Generation | Sampled texts are complete under a seeded untrained model, and a short limit leaves the text incomplete; a large vocabulary is sorted, masked, and drawn from |

## Refusals

`acceptedCalls` runs thirty calls that must be refused. A call that is accepted is listed as `accepted:` with its name, and a refusal with another kind or message is listed with the message it gave.

| Call | Refusal |
| ---- | ------- |
| Expressions with an unclosed or stray parenthesis, a repeat of nothing, an unclosed or reversed class, a reversed count, an anchor, a group that is not supported, a repeat of a repeat, a backslash-b escape, or a count above the limit | Refused with `InvalidArgument`, naming the fault. |
| Schemas that allow any value, use `format`, `multipleOf`, an unknown type, a reference to the root, a missing definition, an object or array without its shape, a required name not declared, reversed lengths, a `pattern` beside `|`, or an empty `enum` | Refused with `UnsupportedOperation`, naming the keyword or cause. |
| A schema that is not JSON; a pattern without texts; a token outside the pattern; a token after the end; a vocabulary that cannot go on; an end token outside the vocabulary; a permitted token without probability | Refused with the kind and message named in the test. |

## Rules

The rules are built by `Rules.schema` over the `GuidedFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `broken` | `broken` | Every claim about guided generation holds. |
| `accepted` | `accepted` | Every call that cannot be guaranteed is refused by name. |

## Diagnostic

A claim that does not hold is written as `not so:` followed by its name. A claim that fails outright is written with its name and failure message. A call that is accepted is written as `accepted:` with its name, and a refusal with the wrong message is written with the message it gave.

## Scope

- Patterns are in [[src/Kit/Inference/Sampling/Pattern]], and the byte table is in [[src/Kit/Inference/Sampling/Automaton]].
- The token rules are in [[src/Kit/Inference/Sampling/Guide]], and the schema reader is in [[src/Kit/Inference/Sampling/Shape]].
- The masked draw is in [[src/Kit/Inference/Sampling/Sampler]], and the generation loop is in [[src/Kit/Inference/Engine/Generator]].

## Grill Log

- **Q:** Why are expected token IDs and texts written out rather than computed?
  **A:** A value computed by the code under test would share its faults. _Rationale:_ the claims check the pattern's meaning, not the code's arithmetic. _Rejected:_ deriving expected tokens from the same tables. **RESOLVED**
- **Q:** Why check generation with untrained weights?
  **A:** The claim is about the constraint, so it must hold whatever the model prefers. _Rationale:_ a seeded model that prefers nothing sensible still ends in a complete text. _Rejected:_ trained weights, which would make the claim depend on the model. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Inference/Sampling/Pattern]]
- [[src/Kit/Inference/Sampling/Automaton]]
- [[src/Kit/Inference/Sampling/Guide]]
- [[src/Kit/Inference/Sampling/Shape]]
- [[src/Kit/Inference/Engine/Generator]]
