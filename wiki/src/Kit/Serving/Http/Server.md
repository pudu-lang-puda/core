---
type: module
path: "@root/src/Kit/Serving/Http/Server.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, http, server, events]
aliases: [HttpServer, Kit.Serving.Http.Server]
---

# Server (Http)

> `@Kit.Serving.Http.Server`: the routes, the event streams, and the lifecycle of a server that answers over HTTP.

## Purpose

Connects the sockets to the desk. A client sends a request, the route picks the action, and the answer goes back on the same connection. Each answer closes its connection. A stream sends server-sent events in chunked transfer, so a client reads each piece as it is made.

## Interface

### Signatures

```pudu
export type Server = { options: ServerOptions, port: Int, desk: Desk, listener: Net.Listener, stopping: Sync.AtomicBool, answers: Sync.AtomicInt }

export fn open(options: ServerOptions, catalog: Catalog) -> Fallible[Server]
export fn serve(server: &Server) -> Fallible[()]
export fn stop(server: &Server) -> ()
```

### Governance

- `open` checks the options with [[src/Kit/Serving/Schemas/Server]], then listens on `host` and `port`. It reads the port the listener got, and builds the desk with `admitted` and `tokens`. A listener that cannot bind, or a port that cannot be read, is an `IoFailure`.
- `serve` starts `workers` worker tasks. It accepts connections and hands each one to a worker through a channel with `workers` places. It returns once `stop` has been called and the workers have finished.
- If fewer workers start than were asked for, `serve` stops the server and returns `ResourceExhausted`. An accept error that is not caused by `stop` returns `IoFailure`.
- `stop` sets the stopping flag and closes the listener.
- The private `ROUTES` table holds four routes: `GET /health`, `GET /v1/models`, `POST /v1/completions`, and `POST /v1/chat/completions`. The query string is ignored when the path is matched.
- A path that is not in the table is refused `UnknownPath`. A known path with another method is refused `WrongMethod`.
- A body must state its length. A chunked body is refused `Malformed`.
- A body announced as larger than `bodyLimit` is refused `TooLarge`. The body is not read.
- A `POST` body must be `application/json`. Any other media type is refused `WrongMedia`, and this is checked before the body is read.
- The body must be UTF-8 text. Its arrival is bounded by `patience`.
- `GET /health` answers `200` with the number of admitted requests. It takes no admission and no lock.
- `GET /v1/models` answers `200` with the names in the catalog.
- A `POST` reads the body with `Requests.readAsk`. A refusal there is sent with its status. Then `Desk.admit` runs the request. A request past the admitted count is refused `Busy` with status 503. Then `Desk.prepare` and `Desk.produce` run.
- A whole answer is sent as one JSON body with status 200 and `Connection: close`.
- A stream starts with an event-stream head that closes the connection after the answer. A conversation sends its opening event first. Each piece is one event. The last event carries the ending and the usage. Then the event `[DONE]` is sent, but only after the last event was sent.
- A failure after the head is sent as one error event with the refusal body, and no `[DONE]`. A refusal before the head is an ordinary JSON refusal.
- `patience` bounds the arrival of the whole request, and each single write of an answer. A write that the peer does not take within `patience` fails.
- After each connection, the server ends its sending side. It then reads for up to one second, to take in what the sender still had under way, and closes the connection.
- A connection that fails inside its handler gets a `Failed` refusal with the message `the request could not be answered`.
- Once `stop` has been called, generations under way end at their next piece of text, with the ending `cancelled`. This holds for whole answers and for streams.
- A receiver that leaves a stream ends its generation at the next token. A whole answer does not notice a receiver that leaves. It runs to its end.
- The server has no encryption and no login. Listen on the loopback address unless the network is trusted.

### Linkage

- **Requires:** [[src/Kit/Serving/Config/Server]] (`ServerOptions`), [[src/Kit/Serving/Schemas/Server]] (`enforceServerOptions`), [[src/Kit/Serving/Protocol/Refusal]], [[src/Kit/Serving/Protocol/Request]], [[src/Kit/Serving/Protocol/Reply]], [[src/Kit/Serving/Models/Catalog]], [[src/Kit/Serving/Answers/Desk]], [[src/Kit/Core/Errors/Error]], and the networking, HTTP, and event-stream modules of the standard library.
- **Consumed by:** the test [[test/Kit/ServingTest]].

## Algorithm

1. `open` checks the options, builds the desk over the catalog, and listens. It reads the real port.
2. `serve` starts the workers. The accept loop sends each connection into the channel. When the loop ends, the channel is closed and the workers are joined.
3. A worker reads the head, matches the route, the method, the body length, and the media type. Each failed step sends its refusal and ends the connection.
4. For the two `GET` routes, the worker writes the reply and ends the connection.
5. For a `POST`, the worker reads the request, admits it, prepares it, and produces the answer. A whole answer is sent at the end. A stream sends each event as its piece is made.
6. The worker calls `dismiss` on the connection, as in the connection rule above.
7. `stop` sets the flag and closes the listener. `serve` then returns.

## Negative Logic (Prohibited Paths)

- Do NOT read a body past `bodyLimit`.
- Do NOT accept a `POST` body whose media type is not `application/json`.
- Do NOT send `[DONE]` after an error event, or after a last event that did not reach the client.
- Do NOT keep a connection open after its answer.
- Do NOT answer one route with another route's reply.
- Do NOT listen on a public address unless the network is trusted.

## Edge Cases

- Health answers during a generation. `admitted` is below `workers`, so one worker is always free for it.
- A client that disconnects during a stream stops the generation at the next token.
- A request past the admitted count is refused `Busy` after its body is read, and before any prompt check.
- A body that is not JSON is refused `Malformed`, with no field.
- `/health?x=1` is answered like `/health`, because the query string is ignored.
- A prompt longer than the context leaves no room for an answer. It is refused `Malformed` with the field `prompt` or `messages`, before any byte is sent. The reading of a long prompt does not pause between tokens, so other answers wait for it to finish.

## Depth

DEPTH DEEP. The routes, the media check, the stream format, and the stop behaviour are all decided here. Deletion test: without this module, each route would parse bodies and write replies on its own, and the stream and the whole answer could disagree on format.

## Grill Log

- **Q:** Why does every answer close its connection?
  **A:** A kept connection would hold a worker between requests, and the workers are few. _Rationale:_ closing each answer keeps the workers free for the next request. _Rejected:_ keep-alive. **RESOLVED**
- **Q:** Why does the server refuse any media type but `application/json`?
  **A:** A page on another site can post only as a simple request, and such a request cannot carry `application/json`. The server refuses every other type before it reads the body, so a page cannot reach a generation this way. _Rationale:_ this protects a server on the loopback address, which has no login. **RESOLVED**
- **Q:** Why is there no `[DONE]` after an error?
  **A:** `[DONE]` means the answer is complete. After an error it is not, and a client that read it would show a partial answer as whole. _Rationale:_ the error event is the last event. **RESOLVED**
- **Q:** Why is health answered without the lock?
  **A:** Health must show the server is up while a generation runs. A health check that took the lock would wait for the generation to end. _Rationale:_ the workers and the admitted count keep a worker free for it. **RESOLVED**
- **Q:** Why is the protocol left without encryption or login?
  **A:** The server is meant for a loopback address or a trusted network. A login would need a secret that the server would then have to keep. _Rationale:_ the default address is the loopback address, so the risk stays on one machine. **RESOLVED**

## Referenced by

- [[test/Kit/ServingTest]]
