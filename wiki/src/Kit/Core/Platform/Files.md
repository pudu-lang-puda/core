---
type: module
path: "@root/src/Kit/Core/Platform/Files.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, core, platform, files, read]
aliases: [Files, Kit.Core.Platform.Files]
---

# Files

> /** @Kit.Core.Platform.Files — the whole content of a file, held at a peak near its size */

## Purpose

Reads the whole content of a file path into one byte buffer. The file is read with one sized request when its size is known. A file that grows or shrinks while it is read is still read to its end, in 64 KiB requests.

## Interface

### Signatures

```pudu
export fn readWhole(path: Str) -> Fallible[Bytes]
```

### Governance

- Callers that need a whole file read it through `readWhole`. They do not join chunks in their own code.
- The size from the metadata is a hint. It sizes the first request and never limits the answer.

## Algorithm

1. Refuse an empty path (`InvalidArgument`).
2. Read the metadata of the path. Refuse a missing file or a folder (`IoFailure`).
3. Ask the reader for the known size in one request.
4. Keep asking for 64 KiB pieces until the reader reports the end of the file.
5. Return one piece as it is. Join several pieces into one buffer.

## Negative Logic (Prohibited Paths)

- Do NOT join pieces pairwise. Each level of the join holds another copy of the file.
- Do NOT stop at the first short answer. A short answer is ordinary.
- Do NOT trust the size as the end of the file. A file can grow.

## Edge Cases

- An empty file returns an empty buffer after the first request reports the end.
- A file of one byte returns one byte.
- A file longer than one 64 KiB piece returns its bytes in order, with no byte repeated or dropped.

## Depth

DEPTH status DEEP. Bounds the peak memory of a read to about the size of the file plus one piece. The measured peak for a 256 MB file is 270 MB with one sized read. Chunked reads joined pairwise peaked at 2390 MB on the same file.

## Grill Log

- **Q:** Why not read the file in chunks and join the chunks pairwise?
  **A:** Every level of the join holds another copy of the data. On a 256 MB file, native, the pairwise join peaked at 2390 MB, and one sized read peaked at 270 MB. Rejected: the pairwise join. **Status:** RESOLVED

- **Q:** Why is the size only a hint?
  **A:** A file can grow or shrink between the metadata call and the read. A size used as a limit would cut a growing file short, and a size used as a guarantee would hide a file that grew. The reader's end-of-file answer decides where the read stops. **Status:** RESOLVED

## Linkage

- **Requires:** `Std.Io`, [[Error]]
- **Consumed by:** [[Binary]], [[Archive]], [[CopyViews]]

## Referenced by

[[Binary]]
[[Archive]]
[[CopyViews]]
