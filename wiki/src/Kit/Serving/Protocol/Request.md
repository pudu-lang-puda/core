---
type: module
path: "@root/src/Kit/Serving/Protocol/Request.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, protocol, request, parsing]
aliases: [Request, Kit.Serving.Protocol.Request]
---

# Request (Protocol)

> `@Kit.Serving.Protocol.Request`: reads a completion or chat body into an `Ask`, or refuses it by field name.

## Purpose

Turns the text of a request body into one `Ask`, which the desk can check and run. The reader checks the shape, the type, and the range of every field. It does not check the model name or the length of the prompt, because those need the catalog and the tokenizer. Those checks are in [[src/Kit/Serving/Answers/Desk]].

## Interface

### Signatures

```pudu
export type Form = Completion | Conversation derives Show, Ord, Encode, Decode
export type Prompt = Plain(Str) | Talk(Array[Message]) derives Show, Ord, Encode, Decode
export type Ask = { model: Str, prompt: Prompt, stream: Bool, tokens: Option[Int], temperature: Float64, topP: Float64, topK: Int, penalty: Float64, seed: Option[Int], stops: Array[Str] } derives Show, Ord, Encode, Decode

export fn promptField(form: Form) -> Str
export fn readAsk(form: Form, text: Str) -> Answerable[Ask]
```

### Governance

- A `Completion` body takes `prompt`, a text. A `Conversation` body takes `messages`, a list of objects with `role` and `content`. The other of the two is refused as an unknown field.
- The known fields are `model`, `prompt` or `messages`, `stream`, `max_tokens`, `temperature`, `top_p`, `top_k`, `repetition_penalty`, `seed`, and `stop`. An unknown field is refused by name. A field that appears twice is refused by name.
- `null` is the same as leaving the field out.
- `model` and the prompt text are not empty. A message `role` is `system`, `user`, or `assistant`. A message has only `role` and `content`, and `content` is text.
- `stream` is a boolean. Absent means `false`.
- `max_tokens` is a whole number of at least 1. Absent leaves `tokens` as `None`, and the desk fills it.
- `temperature` is a number of at least 0. Absent means 1.0. Zero is greedy: the most likely token is always taken.
- `top_p` is a number above 0 and at most 1. Absent means 1.0.
- `top_k` is a whole number of at least 0. Zero means all tokens. Absent means 0.
- `repetition_penalty` is a number of at least 1. Absent means 1.0.
- `seed` is a whole number of at least 0. Absent leaves `seed` as `None`, and the desk fills it.
- `stop` is one text or a list of texts, at most 16 of them, none empty. Absent means no stop texts.
- A whole number field refuses a fraction. A number field refuses a text.
- The first fault refuses the whole body. No part of it is kept.

### Linkage

- **Requires:** [[src/Kit/Serving/Protocol/Refusal]] (`Answerable`, `refuse`, `refuseAll`), [[src/Kit/Tokenizers/Pipeline/Chat]] (`Message`, `Speaker`), and the JSON module of the standard library.
- **Consumed by:** [[src/Kit/Serving/Protocol/Reply]] (`Form`), [[src/Kit/Serving/Answers/Desk]] (`Ask`, `Form`, `promptField`), [[src/Kit/Serving/Http/Server]] (`readAsk`), and the test [[test/Kit/ServingTest]].

## Algorithm

1. `readAsk` parses the body. A body that is not JSON is refused `Malformed`, with the parser's message and no field. A body that is not an object is refused the same way.
2. It checks the keys against the known list for the form. An unknown key is refused by name, and then a repeated key is refused by name.
3. It reads `model`, then the prompt or the messages, then each optional field in turn. It stops at the first refusal.
4. It returns the `Ask`.

## Negative Logic (Prohibited Paths)

- Do NOT pass an unknown field through. A misspelled setting would otherwise be dropped without notice.
- Do NOT clamp a value to its range. `temperature` of -1 is refused, not set to 0.
- Do NOT check the model name here. `Desk.prepare` decides which names exist.
- Do NOT check the token count here. `Desk.prepare` decides how many tokens fit.

## Edge Cases

- `temperature` of 0 is accepted and is greedy.
- `temperature` given as the string `"0"` is refused as a mistyped field.
- `messages` of length 0 is refused. A conversation with no message has nothing to answer.
- A body with `prompt` in a chat request is refused as an unknown field, and so is a body with `messages` in a completion request.
- `max_tokens` of 1.5 is refused as a fraction.

## Depth

DEPTH DEEP. Every value that a client may send is read here, once. Deletion test: without this reader, each route would parse its own body, and an unknown field would reach the model unchecked.

## Grill Log

- **Q:** Why are unknown fields refused rather than ignored?
  **A:** A misspelled setting would then be dropped without notice, and the answer would differ from what the client asked for. _Rationale:_ the refusal names the field, so the client can fix it. _Rejected:_ ignoring unknown fields. **RESOLVED**
- **Q:** Why does the reader give the float fields a value when they are absent, and the desk gives the token limit and the seed?
  **A:** The sampler needs a value for each float field, and the reader holds the one list of those values. The token limit and the seed depend on the model and the clock, so the desk fills them. _Rationale:_ each default lives where its inputs are known. **RESOLVED**
- **Q:** Why is zero temperature greedy rather than an error?
  **A:** Zero is a valid setting in the usual sense of a sampler. The sampler takes the most likely token at zero, so the rule needs no special case. _Rationale:_ the boundary is part of the range. **RESOLVED**
- **Q:** Why does a refusal name the message path rather than the message index alone?
  **A:** A client needs to see both the message and the field inside it. _Rationale:_ `messages[1].role` gives both in one name. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Protocol/Reply]]
- [[src/Kit/Serving/Answers/Desk]]
- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
