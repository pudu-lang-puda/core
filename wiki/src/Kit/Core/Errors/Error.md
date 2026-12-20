---
type: module
path: "@root/src/Kit/Core/Errors/Error.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, errors, core]
aliases: [Error, KitError]
---

# Error

> `@Kit.Core.Errors.Error`: the single error value every fallible operation answers.

## Purpose

Defines the closed set of failure categories, the `KitError` value that carries one category and a message, and the stable diagnostic code each category renders with. Every fallible operation in the package answers with `Result[T, KitError]`, so callers dispatch on the kind and people read the code.

## Interface

### Signatures

```pudu
export type ErrorKind =
  | ShapeMismatch
  | InvalidArgument
  | OutOfBounds
  | UnsupportedDType
  | UnsupportedOperation
  | DeviceUnavailable
  | ResourceExhausted
  | CorruptArtifact
  | IntegrityFailure
  | IoFailure
  | DependencyViolation

export type KindInfo = { code: Str, title: Str }

export type KitError = { kind: ErrorKind, message: Str }

export fn info(kind: ErrorKind) -> KindInfo
export fn raise(kind: ErrorKind, message: Str) -> KitError
export fn fail[T](kind: ErrorKind, message: Str) -> Result[T, KitError]
export fn code(error: &KitError) -> Str
export fn render(error: &KitError) -> Str
```

The `KindInfo` here is distinct from the `KindInfo` of the device module. The two never meet in one scope without qualification.

### Governance

- Codes are stable. A code, once published, is never reassigned to another kind or renumbered.
- The `KINDS` table holds exactly one entry per `ErrorKind`. Adding a kind requires adding its entry in the same change.
- Callers match on `ErrorKind`. Code strings are for people and logs, never for control flow.

| Kind | Code | Title |
| --- | --- | --- |
| ShapeMismatch | AI0101 | shape mismatch |
| InvalidArgument | AI0102 | invalid argument |
| OutOfBounds | AI0103 | out of bounds |
| UnsupportedDType | AI0201 | unsupported dtype |
| UnsupportedOperation | AI0202 | unsupported operation |
| DeviceUnavailable | AI0301 | device unavailable |
| ResourceExhausted | AI0302 | resource exhausted |
| CorruptArtifact | AI0401 | corrupt artifact |
| IntegrityFailure | AI0402 | integrity failure |
| IoFailure | AI0403 | io failure |
| DependencyViolation | AI0501 | dependency violation |

### Linkage

- **Requires:** none. The module is a leaf of the Errors tier.
- **Consumed by:** [[Shape]] (`@root/wiki/src/Kit/Core/Types/Shape.md`) and [[Rules]] (`@root/wiki/src/Kit/Core/Validation/Rules.md`).

## Algorithm

1. `info(kind)` looks the kind up in `KINDS` through `get`.
2. A hit returns the stored `KindInfo`. A miss returns `UNKNOWN`, whose code is `AI0000`.
3. `code(error)` returns `info(error.kind).code`.
4. `render(error)` builds `error[<code>] <title>: <message>` from the info and the message.
5. `fail(kind, message)` wraps `raise` in `Err`, so the caller receives an error result rather than an exception.

## Negative Logic (Prohibited Paths)

- Do NOT dispatch on kind with an if-ladder or a match over code strings. Use the `KINDS` table.
- Do NOT renumber or reuse a published code.
- Do NOT catch an `KitError` and replace its kind with a generic one. Propagate the category that was raised.
- Do NOT panic for a fallible operation. Failures return through `Result`.

## Edge Cases

- A kind missing from `KINDS` renders as `AI0000 unknown`. This is unreachable while the table is complete, so the table must be checked whenever the enum changes.
- An empty message is permitted. The renderer prints the code and title and a trailing colon with nothing after it.

## Depth

DEPTH DEEP. The public surface is three functions and two records, and it removes the need for every caller to know the code table. Deletion test: removing the module scatters category strings and their numbering across every unit.

## Grill Log

- **Q:** Should error kinds dispatch through a table or through a conditional chain?
  **A:** A const table keyed by the enum, holding the prebuilt info values. _Rationale:_ one lookup per kind, a completeness check against one place, and no chain to keep in order. _Rejected:_ an if-ladder or a match on the code string, both of which drift when a kind is added. **RESOLVED**
- **Q:** Why keep the code separate from the kind?
  **A:** Callers match on the kind; the code is for people and logs. _Rationale:_ kinds can be refactored without breaking log parsers, and codes can be stable without constraining the enum. _Rejected:_ exposing only strings, which pushes control flow onto text. **RESOLVED**
- **Q:** Should a failure panic or return a result?
  **A:** Return a result. `fail` yields `Err`. _Rationale:_ failures are expected inputs from untrusted metadata and must be handled by the caller. _Rejected:_ panicking, which cannot be recovered at a boundary. **RESOLVED**
- **Q:** Should each unit define its own error type?
  **A:** No. One value type is shared. _Rationale:_ boundaries would otherwise convert between types at every seam. _Rejected:_ per-unit error types. **RESOLVED**

## Variants

- Rejected: per-unit error enumerations. Each boundary would need conversion code and the codes would collide across units.

## Referenced by

[[Shape]] · [[Rules]]
