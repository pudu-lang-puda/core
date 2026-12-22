---
type: module
path: "@root/src/Kit/Serving/Protocol/Refusal.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, protocol, refusal, errors]
aliases: [Refusal, Kit.Serving.Protocol.Refusal]
---

# Refusal (Protocol)

> `@Kit.Serving.Protocol.Refusal`: the refusals that the server answers with, each with its HTTP status and its type name.

## Purpose

Gives every refusal one shape. A refusal names its kind, the field that caused it when there is one, and a message. The kind decides the HTTP status and the type name, and both come from one table. A client can then read the reason from the body without reading the message text.

## Interface

### Signatures

```pudu
export type RefusalKind = Malformed | UnknownModel | UnknownPath | WrongMethod | WrongMedia | TooLarge | Busy | Failed derives Show, Ord, Encode, Decode
export type Refusal = { kind: RefusalKind, field: Option[Str], message: Str } derives Show, Ord, Encode, Decode
export type Answerable[T] = Result[T, Refusal]

export fn refuse[T](kind: RefusalKind, field: Str, message: Str) -> Answerable[T]
export fn refuseAll[T](kind: RefusalKind, message: Str) -> Answerable[T]
export fn fromError(field: Str, fault: &KitError) -> Refusal
export fn statusOf(refusal: &Refusal) -> Int
export fn bodyOf(refusal: &Refusal) -> JsonMod.Json
```

### Governance

- The private `KINDS` table holds one row for each kind. `statusOf` and `bodyOf` read the status and the type name from it.

| Kind | Status | Type name |
| --- | --- | --- |
| `Malformed` | 400 | `invalid_request` |
| `UnknownModel` | 404 | `unknown_model` |
| `UnknownPath` | 404 | `unknown_path` |
| `WrongMethod` | 405 | `wrong_method` |
| `WrongMedia` | 415 | `wrong_media_type` |
| `TooLarge` | 413 | `body_too_large` |
| `Busy` | 503 | `busy` |
| `Failed` | 500 | `server_error` |

- `refuse` returns a refusal that names a field. `refuseAll` returns one with no field. Both return `Err`.
- `bodyOf` returns the object `{"error": {"message", "type", "field"}}`. `field` is `null` when the refusal names none.
- `fromError` maps `InvalidArgument`, `OutOfBounds`, and `UnsupportedOperation` to `Malformed`, and keeps the field it is given. Any other error becomes `Failed` with no field. The message is kept in both cases.

### Linkage

- **Requires:** [[src/Kit/Core/Errors/Error]] (`KitError`, `ErrorKind`), and the JSON module of the standard library.
- **Consumed by:** [[src/Kit/Serving/Protocol/Request]], [[src/Kit/Serving/Answers/Desk]], [[src/Kit/Serving/Http/Server]], and the test [[test/Kit/ServingTest]].

## Algorithm

1. `refuse` and `refuseAll` build the record and return it as `Err`.
2. `statusOf` reads the status of the refusal's kind from `KINDS`.
3. `bodyOf` reads the type name from the same row, then writes the message, the type name, and the field.
4. `fromError` looks up the error kind in the private `FAULTS` table. A kind found there becomes that kind, and any other kind becomes `Failed`.

## Negative Logic (Prohibited Paths)

- Do NOT answer a refusal with a status that is not in `KINDS`.
- Do NOT copy the request body into a message. A message names a field and a rule.
- Do NOT map an unknown error kind to `Malformed`. A fault in the server is not the client's fault.

## Edge Cases

- A refusal with no field writes `null` for `field`.
- A field path such as `messages[1].role` is kept as one string.
- A kind with no row in `KINDS` falls back to the `Failed` row. Every kind has a row, so the fallback is not reached.

## Depth

DEPTH DEEP. One table decides every status the server sends for a refusal. Deletion test: without this table, each route would pick its own status, and two routes could answer the same fault with different codes.

## Grill Log

- **Q:** Why does the kind decide the status, rather than the route?
  **A:** The same fault can be found on several routes. A kind written once gives one status everywhere. _Rationale:_ the client reads one rule for each kind. _Rejected:_ a status chosen at each call. **RESOLVED**
- **Q:** Why does `fromError` map only argument-type errors to `Malformed`?
  **A:** An invalid argument, an index out of bounds, or an unsupported operation can all come from a value the client sent. Other errors come from the server. _Rationale:_ a server fault must not look like a bad request. **RESOLVED**
- **Q:** Why is the field carried in the body?
  **A:** A client that sends a field the server cannot read needs the name of that field to fix the request. _Rationale:_ the refusal names the field, as the test checks. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Protocol/Request]]
- [[src/Kit/Serving/Answers/Desk]]
- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
