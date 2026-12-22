---
type: module
path: "@root/src/Kit/Tokenizers/Pipeline/Chat.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, pipeline, chat, control-tokens]
aliases: [Chat, Kit.Tokenizers.Pipeline.Chat]
---

# Chat

> `@Kit.Tokenizers.Pipeline.Chat`: conversations written in the turn markers that chat models were trained to read.

## Purpose

Rendering keeps the markers apart from the messages. Markers are control parts, so they encode as control tokens. Messages are plain parts, so a marker typed inside a message stays ordinary text. A message therefore cannot end its own turn or open one for another speaker.

## Interface

### Signatures

```pudu
export type Speaker = System | User | Assistant
export type Message = { speaker: Speaker, text: Str }
export type ChatFormat = Bracketed | Headed | Turns | Instructions

export fn render(format: ChatFormat, messages: &Array[Message], reply: Bool) -> Fallible[Array[Part]]
export fn encode(tokenizer: &Published, format: ChatFormat, messages: &Array[Message], reply: Bool) -> Fallible[Array[Int]]
export fn preview(format: ChatFormat, messages: &Array[Message], reply: Bool) -> Fallible[Str]
```

### Governance

- Each `ChatFormat` has its own table of markers. `Bracketed` wraps each turn in a start and an end marker, `Headed` writes a header with the speaker's name before each turn, `Turns` writes a turn start marker, and `Instructions` puts instruction markers around the user's text.
- Turns must alternate and start with the user. Two user turns in a row, a conversation without a user, and a reply to a reply are each refused by name.
- `reply` opens the assistant's next turn.
- `preview` joins the parts as text for reading. It is not a route to tokens, so `encode` is the only path that produces IDs.

### Linkage

- **Requires:** [[src/Kit/Tokenizers/Pipeline/Published]] (`Part`, `Published`), `Std.Json`, `Std.Option`, `Kit.Core.Errors.Error`.
- **Consumed by:** [[test/Kit/TokenizerFileTest]].

## Grill Log

- **Q:** Why keep messages as plain parts rather than escaping their markers?
  **A:** An escape could be undone by a message that writes the escape itself. _Rationale:_ the split between control and plain parts is structural, so no text can cross it. _Rejected:_ escaping marker text inside messages. **RESOLVED**
- **Q:** Why refuse a malformed conversation instead of repairing it?
  **A:** A repaired turn order is a conversation the user did not write. _Rationale:_ the caller learns the turn order is wrong. _Rejected:_ merging or dropping turns silently. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
- [[test/Kit/TokenizerFileTest]]
- [[src/Kit/Serving/Models/Catalog]]
- [[src/Kit/Serving/Protocol/Request]]
