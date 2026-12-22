---
type: moc
path: "@root/src/Kit/Serving"
tags: [moc, serving]
---

# Serving unit

Serving over HTTP in the configuration, schema, protocol, model, answer, and HTTP tiers. The unit is active at layer 14, Applications. It depends on core, tensor, nn, tokenizers, models, inference, and peft.

Tiers, lowest first: `Config`, `Schemas`, `Protocol`, `Models`, `Answers`, `Http`.

- [[Config/Server]]: `ServerOptions` and the `LOCAL` defaults for a server on the loopback address.
- [[Schemas/Server]]: Checks for `ServerOptions`, including that `admitted` stays below `workers`.
- [[Protocol/Refusal]]: The refusal kinds, their HTTP status and type names, and the error body.
- [[Protocol/Request]]: Reads a completion or chat body into an `Ask`, refusing unknown, doubled, and mistyped fields by name.
- [[Protocol/Reply]]: The JSON values for whole answers, streamed events, the model list, and health.
- [[Models/Catalog]]: Served models, their codecs, and adapters merged into a copy of the weights.
- [[Answers/Flow]]: Turns tokens into text piece by piece, holding back partial characters and stop texts.
- [[Answers/Desk]]: Admits, checks, and runs one generation at a time.
- [[Http/Server]]: The routes, the event stream, and the lifecycle of the server.
