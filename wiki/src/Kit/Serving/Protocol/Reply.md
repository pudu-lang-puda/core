---
type: module
path: "@root/src/Kit/Serving/Protocol/Reply.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, protocol, reply, json]
aliases: [Reply, Kit.Serving.Protocol.Reply]
---

# Reply (Protocol)

> `@Kit.Serving.Protocol.Reply`: the JSON values of whole answers, of streamed events, of the model list, and of health.

## Purpose

Builds the bodies of the answers as JSON values. The object names come from one table keyed by the form, so a completion and a conversation never share a name by mistake. The functions build values and do not send them. The HTTP tier encodes the values to text and sends them.

## Interface

### Signatures

```pudu
export type Heading = { form: Form, id: Str, created: Int, model: Str }
export type Usage = { prompt: Int, answer: Int }
export type Listed = { name: Str, parent: Option[Str] }

export fn idOf(form: Form, number: Int) -> Str
export fn whole(heading: &Heading, text: Str, ending: Str, usage: &Usage) -> Json
export fn opening(heading: &Heading) -> Option[Json]
export fn piece(heading: &Heading, text: Str) -> Json
export fn closing(heading: &Heading, ending: Str, usage: &Usage) -> Json
export fn models(listed: &Array[Listed]) -> Json
export fn health(active: Int) -> Json
```

### Governance

- The private `FORMS` table holds the object names and id prefixes for each form. A completion uses `text_completion` for a whole answer and for each event, and the id prefix `cmpl-`. A conversation uses `chat.completion` for a whole answer, `chat.completion.chunk` for each event, and the id prefix `chatcmpl-`.
- `idOf` joins the prefix of the form and the number.
- `whole` builds one whole answer. A completion carries `text`. A conversation carries `message` with role `assistant` and the text. Both carry `finish_reason` set to the ending word and a `usage` object with `prompt_tokens`, `completion_tokens`, and `total_tokens`.
- `opening` is the first event of a conversation stream. It names the role `assistant` in `delta`, with empty content. A completion stream has no opening event, so `opening` returns `None`.
- `piece` is an event with the next text: `text` for a completion, and `delta.content` for a conversation. It has `finish_reason` set to `null`, and no usage.
- `closing` is the last event. It has no text, an empty `text` or `delta`, the ending word, and the `usage` object.
- `models` builds `{"object": "list", "data": [...]}`. Each entry has `id`, `object` set to `model`, and `parent`, which is the base name for an adapter and `null` otherwise.
- `health` builds `{"status": "ok", "active": n}`, where `n` is the number of requests admitted now.

### Linkage

- **Requires:** [[src/Kit/Serving/Protocol/Request]] (`Form`), and the JSON and option modules of the standard library.
- **Consumed by:** [[src/Kit/Serving/Models/Catalog]] (`Listed`), [[src/Kit/Serving/Http/Server]], and the test [[test/Kit/ServingTest]].

## Algorithm

1. A caller picks the form. Each function reads the object name and the id prefix from `FORMS` at that form.
2. Each function builds its fields in a fixed order. `framed` builds the shared part: `id`, `object`, `created`, `model`, and one choice with index 0.
3. Text is kept as a JSON string. The HTTP tier encodes the value, and the encoder escapes quotes and line breaks.

## Negative Logic (Prohibited Paths)

- Do NOT type an object name in a function. Each name comes from `FORMS`.
- Do NOT write a token count into a streamed piece. Only `closing` and `whole` carry `usage`.
- Do NOT write the `[DONE]` line here. The HTTP tier writes it after a complete stream.

## Edge Cases

- An answer with empty text is a valid whole answer.
- A piece that holds a quote or a line break is escaped by the encoder, and a client reads the same text back.
- A model list with no names has an empty `data` array.

## Depth

DEPTH DEEP. The shapes of every body the server writes live here. Deletion test: without this module, the stream and the whole answer could carry different fields, and a client that parses one would fail on the other.

## Grill Log

- **Q:** Why is the object name keyed by the form and not written in each function?
  **A:** A completion and a conversation must never share a name. A table keyed by the form makes the pairing checkable. _Rationale:_ the names are read in one place. **RESOLVED**
- **Q:** Why does a cancelled answer still say why it ended?
  **A:** The desk reports the ending as `cancelled` when the receiver has left. The whole answer and the last event carry that word. A receiver that has left never reads them, so no client sees a wrong reason. _Rationale:_ the reply is built the same way in every case. **RESOLVED**
- **Q:** Why does only the last event carry the token count?
  **A:** A stream counts its tokens as the pieces go out, and a count in each piece would repeat the same figure. _Rationale:_ one count at the end of the answer. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Models/Catalog]]
- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
