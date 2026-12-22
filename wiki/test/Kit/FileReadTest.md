---
type: test
path: "@root/test/Kit/FileReadTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, platform, files, read]
---

# FileReadTest

Qualification suite for whole-file reads. A file read by `readWhole` returns its bytes in order, including files longer than one 64 KiB piece. Every path that cannot be read is refused by name. The file holds one suite, `FileRead`, with one test. The test passes when a `Rules` schema accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. Test files are written to a scratch folder at the start of the run and removed at the end. Each expected byte sequence is built in the test from a known pattern, so no reader is used to check a reader.

A refusal is checked twice. Its error kind must be `InvalidArgument` or `IoFailure`. Its message must name the path or the cause.

## Claims

| Claim | Checks |
| ----- | ------ |
| long file | A file of 200 KiB, longer than three 64 KiB pieces, comes back byte for byte |
| empty file | An empty file comes back as an empty buffer |
| one byte | A file of one byte comes back as that byte |
| safetensors loader | The safetensors loader answers the bytes of the file, and its header splits from the payload at the declared offset |
| raw tensor loader | The raw tensor loader answers the bytes of the file, and each element decodes to its expected value |

## Refusals

Each call below must be refused. The kind and the message are checked.

| Call | Kind | Named in message |
| ---- | ---- | ---------------- |
| an empty path | `InvalidArgument` | `path` |
| a missing file | `IoFailure` | the path |
| a folder | `IoFailure` | the path |

## Scope

- `readWhole` is in [[src/Kit/Core/Platform/Files]].
- The safetensors loader is in [[src/Kit/Safetensors/Codec/Binary]].
- The raw tensor loader is in [[src/Kit/Tensor/Ops/CopyViews]].

## Grill Log

- **Q:** Why is the long-file claim larger than one piece?
  **A:** A read that stops at the first piece passes a short file and fails a long one. Two hundred KiB forces several requests and their join. _Rejected:_ a claim on a file of one piece, which would not reach the join. **RESOLVED**

- **Q:** Why is the expected content built from a pattern?
  **A:** Writing the bytes with the reader under test would share any error in it. A known pattern lets each byte be checked against its position. _Rejected:_ comparing the read with a second read of the same file. **RESOLVED**

- **Q:** Why are the loaders checked as well as `readWhole`?
  **A:** Both loaders read whole files through `readWhole`, so a fault in the read would reach them. Their own claims show the bytes arrive in the form each loader expects. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
