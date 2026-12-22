---
type: test
path: "@root/test/Kit/ServingTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, serving, http, streaming, adapters, refusals]
---

# ServingTest

Qualification suite for the serving unit. A server starts on the loopback address and answers over real sockets. The file holds one suite, `Serving`, with one test case. That case passes when a `Rules` schema accepts the collected facts. `broken()` runs five claims, each on its own. `faults()` lists the unusable bodies, each sent on its own. `accepted()` opens the sets that must be refused.

## Principle

Answers are compared with values computed apart. The base model is generated directly, without the server, and the server's answer must equal it. An adapter's answer must equal the answer over weights that the test merges with its own loops, written apart from the desk's code. The model is small and seeded, so every token can be checked.

Each server binds port zero and the test reads back the real port. Each test server has its own catalog, so two test servers never share a store. Each run also stops its server, then checks that the server ended and that its port refuses connections.

## Facts

The facts are a `ServingFacts` record with two fields.

| Field | Holds |
| ----- | ----- |
| `broken` | One entry for each claim that does not hold. An entry reads `not so: <claim>` when the claim is false, or `<claim> failed: <message>` when the claim could not be run. |
| `accepted` | One entry for each unusable body that was not refused with the expected status and field. An entry reads `<name> was answered with <status>: <body>`. For an unopened set, an entry reads `accepted: <name>` when the server opened, or `<name> was refused with: <message>` when the open failed with another message. |

## Claims

One row for each `Claim` in `broken()`.

| Claim | Checks |
| ----- | ------ |
| pieces of text | Pieces of text sent by `Flow` join to the whole text. A character split over tokens arrives whole, and a stop text split over tokens ends the answer before it. |
| models and adapters | Base answers equal direct generation, and answers with two adapters equal the answer over weights merged by the test's own loops. Each answer is checked whole and as a stream. The base answer is unchanged after the adapter answers. The model list names the base and each adapter with its parent. |
| conversations and stop texts | A conversation answer equals direct generation, with role `assistant` and object `chat.completion`. A stop text cuts the answer with the ending `stop`. The streamed deltas join to the cut text. A completion with no `max_tokens` makes at least 1 and at most 5 tokens. |
| admitted requests | With one request held, health reports one active request, and a second request is refused `503` with type `busy`. After the held request is released, it and a new request both answer `200`. |
| a receiver that leaves | A streamed request whose client closes after its first bytes stops the generation. Fewer than half of a full answer's decoder calls are made. The admitted place is free again, so the next request is not refused `busy`. |

## Refusals

One row for each entry of `faults()`, with the status and the field that must come back in the body, and one row for each `unopened` entry. An unopened set must fail to open, and its message must hold the text in the last column.

| Unusable body or set | Status | Field |
| -------------------- | ------ | ----- |
| no model | 400 | `model` |
| another model | 404 | `model` |
| no prompt | 400 | `prompt` |
| a prompt without tokens | 400 | `prompt` |
| a list as prompt | 400 | `prompt` |
| a prompt beyond the context | 400 | `prompt` |
| an unknown field | 400 | `best_of` |
| a doubled field | 400 | `seed` |
| no tokens | 400 | `max_tokens` |
| more tokens than fit | 400 | `max_tokens` |
| a part of a token | 400 | `max_tokens` |
| a negative temperature | 400 | `temperature` |
| an endless temperature | 400 | `temperature` |
| no probability | 400 | `top_p` |
| too much probability | 400 | `top_p` |
| a negative choice | 400 | `top_k` |
| a reward for repeating | 400 | `repetition_penalty` |
| a text as flag | 400 | `stream` |
| an empty stop | 400 | `stop` |
| a number as stop | 400 | `stop` |
| messages `[]` | 400 | `messages` |
| messages `"hi"` | 400 | `messages` |
| a role of `robot` | 400 | `messages[1].role` |
| a message with no content | 400 | `messages[0].content` |
| a message with a name | 400 | `messages[0].name` |
| broken JSON | 400 | none |
| a list as body | 400 | none |
| another path | 404 | none |
| another method | 405 | none |
| another media type | 415 | none |
| a large body | 413 | none |
| no request at all | 400 | none |
| unopened: no models | open fails | message holds `at least one model` |
| unopened: a name twice | open fails | message holds `` `base` `` |
| unopened: an adapter for another model | open fails | message holds `layers.7.attn.wq` |
| unopened: an adapter of another shape | open fails | message holds `does not fit` |
| unopened: no worker beyond the admitted | open fails | message holds `admitted` |
| unopened: a port out of range | open fails | message holds `port` |

## Diagnostic

A failed claim is listed in `broken` with its name and, when the claim could not run, the message of the error. A refusal that was accepted, or answered with another status or field, is listed in `accepted` with its name, its status, and its body. An unopened set that opened, or failed with another message, is listed in `accepted` as well. The test prints each of these lines to the error output before it reports the suite result. A claim that cannot start its sockets reports the message of the error.

## Scope

- The server is in [[src/Kit/Serving/Http/Server]], and its routes and streams are there.
- The options and their checks are in [[src/Kit/Serving/Config/Server]] and [[src/Kit/Serving/Schemas/Server]].
- The refusals and their table are in [[src/Kit/Serving/Protocol/Refusal]], the reader is in [[src/Kit/Serving/Protocol/Request]], and the objects are in [[src/Kit/Serving/Protocol/Reply]].
- The catalog and the merged weights are in [[src/Kit/Serving/Models/Catalog]].
- The desk and its lock are in [[src/Kit/Serving/Answers/Desk]], and the pieces are in [[src/Kit/Serving/Answers/Flow]].
- The direct generation that the answers are compared with is in [[src/Kit/Inference/Engine/Generator]].

## Grill Log

- **Q:** Why compare with direct generation rather than with fixed text?
  **A:** A fixed text would break whenever the model changed in a way that does not matter here. Direct generation shows that the server adds nothing and drops nothing. _Rationale:_ the answer must equal the answer the engine gives. **RESOLVED**
- **Q:** Why merge the adapter with the test's own loops?
  **A:** A check that used the desk's merge would pass even if the merge were wrong. Independent loops catch a wrong target or a wrong dtype. _Rationale:_ the reference is written apart from the code it checks. **RESOLVED**
- **Q:** Why check the base answer after the adapter answers?
  **A:** A merge that changed the base would show only in a later base request. _Rationale:_ the check runs the base request again after the adapters. **RESOLVED**
- **Q:** Why does the receiver-leaves claim count decoder calls rather than time?
  **A:** A time bound is slow on some machines and fast on others. The count of decoder calls shows the generation stopped. _Rationale:_ the count is exact for a seeded model. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Serving/_MOC]]
- [[src/Kit/Serving/Config/Server]]
- [[src/Kit/Serving/Schemas/Server]]
- [[src/Kit/Serving/Protocol/Refusal]]
- [[src/Kit/Serving/Protocol/Request]]
- [[src/Kit/Serving/Protocol/Reply]]
- [[src/Kit/Serving/Models/Catalog]]
- [[src/Kit/Serving/Answers/Flow]]
- [[src/Kit/Serving/Answers/Desk]]
- [[src/Kit/Serving/Http/Server]]
