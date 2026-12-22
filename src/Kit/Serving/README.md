# `Kit.Serving`

**Layer 14 — Applications** · `Requires: core, tensor, nn, tokenizers, models, inference, peft`

> Completions and conversations over HTTP, whole or streamed, with a bounded desk, checked requests, and adapters merged into a copy of the weights.

## Routes

| Method | Path | Answer |
|---|---|---|
| `GET` | `/health` | `{"status": "ok", "active": n}`, where `n` counts the admitted requests |
| `GET` | `/v1/models` | Every name the server answers to, with the base of each adapter |
| `POST` | `/v1/completions` | A continued text, whole or as server-sent events |
| `POST` | `/v1/chat/completions` | A reply to a conversation, whole or as server-sent events |

A `POST` body must be `application/json`. A refusal carries a status and a JSON body. When a field caused it, the body names that field.

## Request fields

| Field | Type | Default | Rule |
|---|---|---|---|
| `model` | text | required | A served model or adapter name |
| `prompt` or `messages` | text, or list of `{role, content}` | required | Not empty; roles are `system`, `user`, `assistant` |
| `stream` | boolean | `false` | Sends server-sent events |
| `max_tokens` | integer | server limit | At least 1, and within the room left in the context |
| `temperature` | number | `1.0` | At least 0; zero is greedy |
| `top_p` | number | `1.0` | Above 0 and at most 1 |
| `top_k` | integer | `0` | At least 0; zero means all tokens |
| `repetition_penalty` | number | `1.0` | At least 1 |
| `seed` | integer | chosen by the server | At least 0 |
| `stop` | text or list of texts | none | At most 16 texts, none empty |

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Server` | `ServerOptions` and the `LOCAL` defaults for the loopback address |
| `Schemas` | `Server` | Checks of the start options, including `admitted` below `workers` |
| `Protocol` | `Refusal`, `Request`, `Reply` | Refusal kinds and statuses, the request reader, and the JSON of answers |
| `Models` | `Catalog` | Served models, codecs, and adapters merged into a copy of the weights |
| `Answers` | `Flow`, `Desk` | Text held until whole, admission, checks, and one generation at a time |
| `Http` | `Server` | Routes, server-sent events, and the connection lifecycle |
