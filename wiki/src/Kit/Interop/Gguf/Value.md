---
type: module
path: "@root/src/Kit/Interop/Gguf/Value.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, gguf, value, metadata]
aliases: [Value, Kit.Interop.Gguf.Value]
---

# Value

> /** @Kit.Interop.Gguf.Value — metadata values of an archive, read and written byte for byte */

## Purpose

Reads and writes the typed metadata values of a model archive. Each value keeps its kind, so a value read from an archive and written again gives the same bytes.

## Interface

### Signatures

```pudu
export type ValueKind = U8 | I8 | U16 | I16 | U32 | I32 | F32 | Flag | Text | List | U64 | I64 | F64
export type Value = Whole(ValueKind, Int) | Long(UInt64) | Real(ValueKind, Float64) | Truth(Bool) | Words(Str) | Many(ValueKind, Array[Value])

export fn read(bytes: &Bytes, at: Int) -> Fallible[(Value, Int)]
export fn write(value: &Value) -> Fallible[Bytes]
export fn readText(bytes: &Bytes, at: Int) -> Fallible[(Str, Int)]
export fn readCount(bytes: &Bytes, at: Int) -> Fallible[(Int, Int)]
export fn writeText(text: Str) -> Fallible[Bytes]
export fn writeCount(count: Int) -> Fallible[Bytes]
```

`read` answers the value and the offset just after it. `Long` holds the unsigned 64-bit kind, and `Whole` holds every kind that fits `Int`.

### Governance

- One const factory table `KINDS` gives every kind its number, its width in bytes, and its least and greatest whole number. The table is the only place these facts are written down.
- All numbers are little-endian.
- A truth value other than 0 or 1 is corrupt.
- Text must be UTF-8.
- Lists may nest, up to 16 deep.
- Every read is checked against the end of the bytes, so a false count cannot cause a large allocation.

## Linkage

- **Requires:** none
- **Referenced by:** [[src/Kit/Interop/Gguf/Archive]]

## Algorithm

1. Read the kind number, look up its row in `KINDS`, and refuse a number that has no row.
2. Read the payload at the row's width, or read a count and then each element of a list.
3. A text payload is a count of bytes followed by those bytes, checked as UTF-8.
4. A list payload is a kind, a count, and that many values of the kind, each read by the same rules, one level deeper.
5. Write mirrors the reads: the kind number, then the payload at the row's width.

## Negative Logic (Prohibited Paths)

- Do NOT allocate for a count before the bytes it promises have been checked to exist.
- Do NOT accept a truth value other than 0 or 1.
- Do NOT write a value whose kind does not match its payload.
- Do NOT read past the end of the bytes.

## Edge Cases

- An empty text is a count of zero and no bytes.
- An empty list is accepted with its element kind.
- A list nested 17 levels deep is refused.
- A count that is larger than the bytes left is refused before anything is allocated.

## Grill Log

- **Q:** Why keep the kind beside the number?
  **A:** Writing gives back the same bytes only if the width is known. **Status:** RESOLVED
- **Q:** Why is the unsigned 64-bit value its own case?
  **A:** Half of its range does not fit `Int`. **Status:** RESOLVED

## Referenced by

- [[src/Kit/Interop/Gguf/Archive]]
