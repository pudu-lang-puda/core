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

Defines the closed set of failure categories, the `KitError` value that carries one category and a message, and the stable diagnostic code each category renders with. Every fallible operation in the package answers with `Fallible[T]`, a result over `KitError`, so callers dispatch on the kind and people read the code. The result shapes shared across the package are defined here beside `KitError`: the plain fallible result, the result of a step that passes state on, and the callback shapes with the package error filled in.

## Interface

### Signatures

```pudu
export type ErrorKind =
  | ShapeMismatch
  | InvalidArgument
  | OutOfBounds
  | UndefinedResult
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
export type Fallible[T] = Result[T, KitError]
export template Threaded[S, T, E = KitError] { Result[(S, T), E] }
export template Attempt[I, O = I] { TryMapper[I, O, KitError] }
export template AttemptOn[S, R = S] { TryProjection[S, R, KitError] }
export template AttemptWith[A, B, O = B] { TryBiMapper[A, B, O, KitError] }

export fn info(kind: ErrorKind) -> KindInfo
export fn raise(kind: ErrorKind, message: Str) -> KitError
export fn fail[T](kind: ErrorKind, message: Str) -> Fallible[T]
export fn code(error: &KitError) -> Str
export fn render(error: &KitError) -> Str
```

The `KindInfo` here is distinct from the `KindInfo` of the device module. The two never meet in one scope without qualification.

### Governance

- Codes are stable. A code, once published, is never reassigned to another kind or renumbered.
- The `KINDS` table holds exactly one entry per `ErrorKind`. Adding a kind requires adding its entry in the same change.
- Callers match on `ErrorKind`. Code strings are for people and logs, never for control flow.
- No signature spells out `Result[T, KitError]`. Use `Fallible[T]`. A two-part result whose first part is carried state names `Threaded` through the state's own alias (`Taped`, `Drawn`, `Passed`, `Stored`).
- A callback that fails with the package error uses the `Attempt`, `AttemptOn`, or `AttemptWith` template. An `Attempt` output defaults to its input, and `AttemptWith` defaults to its second argument.

| Kind | Code | Title |
| --- | --- | --- |
| ShapeMismatch | AI0101 | shape mismatch |
| InvalidArgument | AI0102 | invalid argument |
| OutOfBounds | AI0103 | out of bounds |
| UndefinedResult | AI0104 | undefined result |
| UnsupportedDType | AI0201 | unsupported dtype |
| UnsupportedOperation | AI0202 | unsupported operation |
| DeviceUnavailable | AI0301 | device unavailable |
| ResourceExhausted | AI0302 | resource exhausted |
| CorruptArtifact | AI0401 | corrupt artifact |
| IntegrityFailure | AI0402 | integrity failure |
| IoFailure | AI0403 | io failure |
| PeerLost | AI0404 | peer lost |
| DependencyViolation | AI0501 | dependency violation |

### Linkage

- **Requires:** [[Callback]] (`TryMapper`, `TryProjection`, `TryBiMapper`), which the `Attempt` templates name. Callback imports nothing, so the dependency runs one way. The module is a leaf of the Errors tier.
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
- Do NOT spell out `Result[T, KitError]` or a state and value pair in a signature. Use `Fallible`, `Threaded`, or the state's own alias.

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
- **Q:** Why define `Threaded`, `Attempt`, `AttemptOn`, and `AttemptWith` as templates rather than plain aliases?
  **A:** A template takes a default argument, so the common case names one type, and a result with another error type stays possible. _Rationale:_ `Fallible[Tensor]` and `Attempt[I, O]` read as the whole signature, and a caller that needs another error passes it explicitly. _Rejected:_ aliases alone, which fix the error and leave no way to name a different one without restating the arrow or result form. **RESOLVED**
- **Q:** Why do these shapes live beside `KitError` and not in `Callback`?
  **A:** `Callback` imports nothing and must not know the error type. The `Attempt` templates import the arrow shapes from `Callback` and add the package error here. _Rationale:_ the function shapes stay usable with any error type, and the package error is named in one module. _Rejected:_ defining the templates in `Callback`, which would make the lowest tier depend on the error module. **RESOLVED**

## Variants

- Rejected: per-unit error enumerations. Each boundary would need conversion code and the codes would collide across units.

## Referenced by

[[Shape]] · [[Rules]] · [[src/Kit/Distributed/Process/Frame]] · [[src/Kit/Distributed/Process/Group]] · [[src/Kit/Distributed/Process/Collective]] · [[src/Kit/Distributed/Schemas/Group]] · [[test/Kit/ProcessGroupTest]] · [[src/Kit/Classical/_MOC]]
