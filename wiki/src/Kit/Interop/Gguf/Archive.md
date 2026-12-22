---
type: module
path: "@root/src/Kit/Interop/Gguf/Archive.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, gguf, archive]
aliases: [Archive, Kit.Interop.Gguf.Archive]
---

# Archive

> /** @Kit.Interop.Gguf.Archive — whole model archives: metadata, tensor directory, and data */

## Purpose

Reads and writes whole model archives: the header, the metadata, the directory of tensors, and the tensor data. Tensors are decoded only when they are asked for.

## Interface

### Signatures

```pudu
export type Entry = { name: Str, shape: Array[Int], encoding: Int, offset: Int }
export type Archive = { version: Int, metadata: Array[(Str, Value)], entries: Array[Entry], alignment: Int, data: Bytes }
export type Stored = { name: Str, tensor: Tensor, kind: GgufTensorType }

export fn parse(bytes: &Bytes) -> Fallible[Archive]
export fn load(path: Str) -> Fallible[Archive]
export fn metadataOf(archive: &Archive, key: Str) -> Option[Value]
export fn tensorOf(archive: &Archive, name: Str) -> Fallible[Tensor]
export fn write(metadata: &Array[(Str, Value)], tensors: &Array[Stored]) -> Fallible[Bytes]
export fn save(path: Str, metadata: &Array[(Str, Value)], tensors: &Array[Stored]) -> Fallible[()]
```

`tensorOf` decodes one entry through [[src/Kit/Interop/Gguf/Blocks]] and answers a new tensor. Nothing else is decoded.

### Governance

- The file names the fastest dimension first, so shapes are reversed when read and when written.
- Offsets count from the start of the data, and each is a multiple of the alignment.
- The alignment is the metadata value `general.alignment`. It is 32 when the key is absent, and it must be a multiple of 8.
- Files are read through `Kit.Core.Platform.Files.readWhole`, whose peak stays near the size of the file.

## Linkage

- **Requires:** [[Value]], [[Blocks]], [[Format]], the tensor unit (`Kit.Tensor`)
- **Referenced by:** [[test/Kit/ModelArchiveTest]]

## Algorithm

1. Parse the header and check the magic, the version, and the counts against the bytes that remain.
2. Read the metadata in order, keeping each key's kind.
3. Read the directory in order. Each entry keeps its name, its reversed shape, its encoding number, and its offset.
4. Check the alignment, then check each offset: it lies inside the data and is a multiple of the alignment.
5. Padding between the directory and the data, and between tensors, is written as zero bytes.
6. `tensorOf` looks the name up, finds its encoding by number, and decodes only that entry.

## Negative Logic (Prohibited Paths)

- Do NOT decode every tensor on parse.
- Do NOT answer a tensor whose encoding this package cannot decode.
- Do NOT accept a repeated metadata key or tensor name.
- Do NOT accept an offset outside the data, or a name longer than 64 bytes.
- Do NOT read a big-endian file.

## Edge Cases

- An encoding this package cannot decode stays listed in the directory, and is refused only when its tensor is asked for.
- A block encoding needs a last dimension that is a multiple of 32. A shape that is not is refused.
- A written archive keeps the order of its metadata, its kinds, and its tensors, so reading it and writing it again gives the same bytes.

## Grill Log

- **Q:** Why decode tensors one by one on request?
  **A:** Decoded values take several times the size of the archive, so only those in use should exist. **Status:** RESOLVED
- **Q:** What makes a written archive identical when read and written again?
  **A:** Metadata keeps order and kinds, tensors keep order, and padding is always zero. **Status:** RESOLVED

## Referenced by

- [[test/Kit/ModelArchiveTest]]
