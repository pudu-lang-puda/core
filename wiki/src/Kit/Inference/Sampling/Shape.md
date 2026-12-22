---
type: module
path: "@root/src/Kit/Inference/Sampling/Shape.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling, schema, json]
---

# Shape

> `@Kit.Inference.Sampling.Shape`: the JSON texts that a JSON schema allows, as a pattern.

## Purpose

Each schema becomes one pattern. Every text of the pattern is valid under the schema. The pattern is one spelling of the schema: members come in the declared order, undeclared members are left out, and one space may follow a colon or a comma. A keyword that would be ignored is refused by name, so the pattern never allows more than the schema.

## Interface

### Signatures

```pudu
export fn parse(text: Str) -> Fallible[Pattern]
export fn fromJson(schema: &Json) -> Fallible[Pattern]
export fn quoted(pattern: &Pattern) -> Pattern
```

### Governance

- `parse` refuses text that is not JSON with `InvalidArgument`.
- Supported types are `string`, `integer`, `number`, `boolean`, `null`, `array`, and `object`, and a list of these.
- Supported keywords are `$ref`, `const`, `enum`, `anyOf`, `minLength`, `maxLength`, `pattern`, `minimum`, `maximum`, `items`, `minItems`, `maxItems`, `properties`, `required`, and `additionalProperties`. Annotation keywords such as `title` and `description` are ignored.
- A keyword that is not supported for the type, a combination such as `pattern` with a length, a schema that allows any value, a reference outside the document, and an empty `enum` or `anyOf` are refused with `UnsupportedOperation`, and the message names the keyword.
- A `required` name that is not declared in `properties` is refused.
- A schema nested deeper than 32 levels is refused, because it is taken to contain itself.
- `quoted` escapes the characters that a JSON string cannot hold as they are.

### Linkage

- **Requires:** [[src/Kit/Inference/Sampling/Pattern]], [[src/Kit/Inference/Sampling/Automaton]] (by test), `Std.Json`, `Std.Text`, `Kit.Core.Errors.Error`.
- **Consumed by:** [[test/Kit/GuidedGenerationTest]].

## Grill Log

- **Q:** Why refuse a keyword that would be ignored rather than skip it?
  **A:** A skipped keyword lets the pattern allow texts the schema forbids. _Rationale:_ the module comment states that a keyword that would be ignored is refused by name. _Rejected:_ silently skipping unsupported keywords. **RESOLVED**
- **Q:** Why is one spelling used for the members of an object?
  **A:** A pattern over every ordering of members would multiply the states without adding valid texts. _Rationale:_ the declared order is one valid spelling, so every text of the pattern is still valid. _Rejected:_ all member orders. **RESOLVED**
- **Q:** Why refuse a pattern keyword that sits beside a choice without a group?
  **A:** An anchor beside `|` would bind to one choice alone, which would change the set the schema allows. _Rationale:_ the reader refuses the ambiguous form and asks for a group. _Rejected:_ guessing the intended anchoring. **RESOLVED**

## Referenced by

- [[src/Kit/Inference/_MOC]]
- [[test/Kit/GuidedGenerationTest]]
