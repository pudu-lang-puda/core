---
type: module
path: "@root/src/Kit/Core/Numeric/Hash.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, hash, fnv]
aliases: [Hash, Kit.Core.Numeric.Hash, fnv64]
---

# Hash

> `@Kit.Core.Numeric.Hash`: the 64-bit FNV-1a digest of text, shared by checksums and request bucketing.

## Purpose

The digest serves two jobs: a checksum for the data unit's text formats, and a stable bucket for the inference unit's request routing. Both units read it from this module, so neither imports the other. The digest is not a security primitive. It detects accidental change and spreads keys evenly; it gives no protection against a chosen input.

## Interface

### Signatures

```pudu
export fn fnv64(text: Str) -> UInt64
```

### Governance

- `fnv64` digests the UTF-8 bytes of `text`. Two texts that differ in any character differ in their byte sequence, so they are hashed on their bytes and not on their characters or their lengths.
- The result is the same on every platform, because the bytes of a `Str` are fixed by its encoding.
- Multiplication wraps modulo 2^64. The function never fails and never refuses an input.
- The function holds no state and reads no configuration.

### Linkage

- **Requires:** `Std.Bytes` (the UTF-8 bytes of a text and their array view) and `Std.Option` (the checked conversion of an octet to a 64-bit word).
- **Consumed by:** [[src/Kit/Data/Formats/Parse]] (`checksumFnv64`) and [[src/Kit/Inference/Serving/Production]] (`routeRequest`).

## Algorithm

1. Start from the FNV-1a 64-bit offset basis `0xcbf29ce484222325`.
2. For each byte of the UTF-8 encoding, in order, XOR the byte into the digest, then multiply the digest by the FNV-1a 64-bit prime `0x100000001b3` with wrapping arithmetic.
3. Return the digest.

The empty text returns the offset basis unchanged.

## Negative Logic (Prohibited Paths)

- Do NOT use `fnv64` to store passwords, to authenticate a message, or to make a value unguessable. It is not a keyed or cryptographic hash.
- Do NOT hash key lengths or character counts in place of the bytes. A length-based digest sends every key of one length to the same bucket.

## Edge Cases

- The empty text digests to `0xcbf29ce484222325`.
- Multi-byte characters contribute every byte of their UTF-8 encoding, so `"é"` and `"e"` digest differently.

## Depth

DEPTH status DEEP. A single pure function with fixed constants and no branches on the input, so every caller gets the same digest for the same bytes.

## Grill Log

- **Q:** Why does this digest live in core?
  **A:** The data unit's text checksum and the inference unit's request routing both need the same digest, and neither may import the other. Core is the lowest shared tier, so both units depend on it and neither depends on the other. _Rationale:_ one definition of the digest, read by both. _Rejected:_ copying the function into each unit, which would let the two digests drift apart. **RESOLVED**

## Referenced by

- [[src/Kit/Core/_MOC]]
- [[src/Kit/Data/Formats/Parse]]
- [[src/Kit/Inference/Serving/Production]]
- [[test/Kit/RequestRoutingTest]]
