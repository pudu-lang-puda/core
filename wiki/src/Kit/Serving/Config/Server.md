---
type: module
path: "@root/src/Kit/Serving/Config/Server.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, config, server]
aliases: [ServerConfig, Kit.Serving.Config.Server]
---

# Server (Config)

> `@Kit.Serving.Config.Server`: the options of a server, and the defaults for a server on the loopback address.

## Purpose

Holds the settings that a server needs before it starts. The record has no behaviour of its own. Its checks live in [[src/Kit/Serving/Schemas/Server]]. The `LOCAL` value gives a full set of settings, so a caller who wants the defaults does not write each field.

## Interface

### Signatures

```pudu
export type ServerOptions = { host: Str, port: Int, workers: Int, admitted: Int, bodyLimit: Int, patience: Int, tokens: Int } derives Show, Ord, Encode, Decode

export const LOCAL: ServerOptions = ServerOptions{host: "127.0.0.1", port: 0, workers: 8, admitted: 4, bodyLimit: 1048576, patience: 30000, tokens: 256}
```

### Governance

- `host` is the address the listener binds. `LOCAL` uses the loopback address.
- `port` is the port to listen on. Zero lets the system choose one. `Server.port` then holds the port that was bound.
- `workers` is the number of connections answered at the same time. Each worker takes one connection at a time.
- `admitted` is the number of requests for text that may run at once. It is below `workers`, so one worker is always free for the other routes. A request past this number is refused `Busy`.
- `bodyLimit` is the largest request body in bytes. A body announced as larger is refused `TooLarge` before it is read.
- `patience` is the time in milliseconds for a whole request to arrive, and for each single write of an answer.
- `tokens` is the most tokens of an answer when the request names no `max_tokens`.

### Linkage

- **Requires:** none. The record uses only `Str` and `Int`, and the `Show`, `Ord`, and `Encode`/`Decode` derivations.
- **Consumed by:** [[src/Kit/Serving/Schemas/Server]] (the checks), and [[src/Kit/Serving/Http/Server]] (the start, the admitted count, and the default tokens).
- **Consumed by tests:** [[test/Kit/ServingTest]].

## Algorithm

This module has no algorithm. The caller builds the record. The schema checks it, and the server reads it when it opens.

## Negative Logic (Prohibited Paths)

- Do NOT read a value from the environment into this record. The caller states each field.
- Do NOT let `LOCAL` bind a public address. Its host is the loopback address.
- Do NOT fill a missing field from `LOCAL` inside the server. A caller who wants the defaults uses `LOCAL` as a whole.

## Edge Cases

- A port of zero is valid. The server then reports the real port in `Server.port`.
- A `tokens` value applies to every request that names no `max_tokens`. A request's own `max_tokens` replaces it for that request only.

## Depth

DEPTH DEEP. The record fixes the contract between the caller, the schema, the desk, and the server. Deletion test: without this record, each function would take seven loose arguments, and the defaults would be spread across the server.

## Grill Log

- **Q:** Why is `admitted` a separate setting from `workers`?
  **A:** Health must answer while a generation runs. Keeping at least one worker free for requests that take no lock lets health answer during a generation. _Rationale:_ the check in [[src/Kit/Serving/Schemas/Server]] keeps `admitted` below `workers`. _Rejected:_ one count for both. **RESOLVED**
- **Q:** Why does `LOCAL` use the loopback address?
  **A:** The protocol has no encryption and no login. A server on the loopback address is reachable only from the same machine. _Rationale:_ listening on a public address is a deliberate choice for a trusted network. **RESOLVED**
- **Q:** Why is the body limit in bytes?
  **A:** The limit applies before the body is read, so it must be counted in the same unit as the bytes received. _Rationale:_ one unit avoids a conversion at the boundary. **RESOLVED**
- **Q:** Why does the record have no defaults of its own?
  **A:** A default inside the record would hide a missing setting. `LOCAL` gives the defaults as one whole value. _Rationale:_ every field is stated where the server is opened. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Schemas/Server]]
- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
