---
type: module
path: "@root/src/Kit/Serving/Answers/Flow.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, answers, streaming, tokens]
aliases: [Flow, Kit.Serving.Answers.Flow]
---

# Flow (Answers)

> `@Kit.Serving.Answers.Flow`: turns tokens into text piece by piece, holding back what is not yet whole.

## Purpose

A model makes tokens, and a token may end in the middle of a character or in the middle of a stop text. A stream must not send either of those, because the client would show a broken character or a stop text that the answer should not contain. `Flow` decides, for each token, what text is safe to send now.

## Interface

### Signatures

```pudu
export type Flow = { tokens: Array[Int], told: Int, held: Str, stops: Array[Str], over: Bool }
export type Step = { flow: Flow, text: Str }

export fn start(stops: &Array[Str]) -> Flow
export fn add(flow: &Flow, token: Int, words: Mapper[Array[Int], Fallible[Str]]) -> Fallible[Step]
export fn finish(flow: &Flow, words: Mapper[Array[Int], Fallible[Str]]) -> Fallible[Step]
```

### Governance

- `start` builds a flow with no tokens, no text held, and the stop texts.
- `add` takes one token. It returns the flow after the token and the text that is safe to send now. The text is empty when nothing is safe yet.
- A character whose bytes have not all arrived is held until they do. A text that could begin a stop text is held back too.
- When a stop text is found, `add` sends the text before the earliest stop text, and sets `over`. After `over`, `add` and `finish` send nothing.
- `finish` sends what is still held when the generation ends. It holds nothing back, and bytes that never formed a character are sent as replacement characters.
- Only the tokens since the last token that produced new text are decoded. The cost of one token does not grow with the length of the answer.
- The text that `add` sends, followed by the text that `finish` sends, is the whole answer with any stop text removed.

### Linkage

- **Requires:** [[src/Kit/Core/Errors/Error]] (`Fallible`), [[src/Kit/Core/Functions/Callback]] (`Mapper`), [[src/Kit/Tokenizers/Text/Bytewise]] (`REPLACEMENT`), and the text module of the standard library.
- **Consumed by:** [[src/Kit/Serving/Answers/Desk]] (`start`, `add`, `finish`), and the test [[test/Kit/ServingTest]].

## Algorithm

1. `start` builds an empty flow with the stop texts.
2. `add` returns the flow unchanged with empty text when it is over. Otherwise it appends the token and decodes the tokens since the last text was sent. The text new since the earlier decode is the fresh text.
3. If the fresh text is empty, or ends in a replacement character, nothing is sent yet.
4. Otherwise `released` joins the held text and the fresh text. It cuts at the earliest stop text, or else sends all but the longest end of the text that some stop text begins with.
5. `finish` releases everything held.

## Negative Logic (Prohibited Paths)

- Do NOT decode the whole answer for each token. The cost would grow with every token.
- Do NOT send a character whose bytes have not all arrived. The client would show a replacement symbol.
- Do NOT send a stop text, or any text after it.
- Do NOT take tokens after the flow is over.

## Edge Cases

- A multi-byte character split over two tokens is held until its last token arrives, then emitted whole.
- A stop text split over two tokens is held after its first part, and then either emitted or cut.
- An empty stop list means only the end of the generation ends the answer.
- `finish` after a stop text sends nothing.

## Depth

DEPTH DEEP. The rule that keeps pieces whole and stop texts hidden lives here. Deletion test: without this module, each stream would decode the whole answer for every token, and a stream would send broken characters or stop texts.

## Grill Log

- **Q:** Why hold back a possible stop text rather than send it and retract it?
  **A:** A sent piece cannot be taken back. A held piece costs only a short delay. _Rationale:_ the client never sees a stop text. **RESOLVED**
- **Q:** Why decode only the tokens since the last text?
  **A:** Decoding the whole answer for each token makes a long answer slow. The tokens since the last text hold everything that a character or a stop text can need. _Rationale:_ the cost of a token stays the same to the end of the answer. **RESOLVED**
- **Q:** Why must the pieces equal the whole text?
  **A:** A client that joins the pieces must get the same answer as a client that asked for the whole answer. _Rationale:_ the test checks that the joined pieces equal the expected text. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Answers/Desk]]
- [[test/Kit/ServingTest]]
