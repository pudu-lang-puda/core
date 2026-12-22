---
type: module
path: "@root/src/Kit/Models/Registry/Fetch.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, registry, fetch, digest, deep]
aliases: [Fetch, Kit.Models.Registry.Fetch]
---

# Fetch

> /** @Kit.Models.Registry.Fetch — published files, downloaded once and never used before their digest is checked */

## Purpose

Fetches a published artifact into a local folder, resuming an interrupted download and answering only with a file whose SHA-256 digest was checked. The transport is an argument, so every rule about interruptions and wrong answers is tested without a network.

## Interface

### Signatures

```pudu
export type Artifact = { url: Str, name: Str, sha256: Str }
export type Span = { url: Str, from: Int, count: Int }
export type Part = { from: Int, total: Int, body: Bytes }
export type Transport = Attempt[Span, Option[Part]]

export fn cached(artifact: &Artifact, folder: Str) -> Fallible[Option[Str]]
export fn fetch(artifact: &Artifact, folder: Str) -> Fallible[Str]
export fn fetchWith(artifact: &Artifact, folder: Str, transport: Transport) -> Fallible[Str]
export fn partOf(span: &Span, response: &Response) -> Fallible[Option[Part]]
```

`Transport` answers `None` when nothing lies at that offset.

### Governance

- The digest is required and is 64 hexadecimal digits.
- Addresses must be `https`.
- Names are plain file names, with no path separators.
- A file lives at `folder/digest/name`. Its unfinished form lives at the same path with `.part` appended.

## Linkage

- **Requires:** `Std.Http`, `Std.Http.Retry`, `Std.Fs`, `Std.Io`, [[Digest]], [[Error]]
- **Referenced by:** [[test/Kit/ArtifactFetchTest]]

## Algorithm

1. Validate the artifact: digest, address, and name.
2. A cached file whose digest matches is answered without network access. A cached file whose digest does not match is removed.
3. An unfinished file whose digest already matches is moved into place.
4. Otherwise ask for spans of 8 MiB from the unfinished file's size on, and append each span.
5. A server that ignores spans answers the whole file, which replaces the unfinished one.
6. An offset the server does not have discards the unfinished file and starts again once.
7. When all bytes are there, check the digest, then rename the file into place. On a mismatch, remove the file and refuse with `IntegrityFailure`.

## Negative Logic (Prohibited Paths)

- Do NOT answer a path whose digest was not checked in this call.
- Do NOT keep a file that failed its digest check.
- Do NOT follow a total that changes between spans.
- Do NOT put the unfinished file at the final path.

## Edge Cases

- An interruption keeps what arrived, and the next call continues from it.
- Two processes that write the same unfinished file can spoil it. The digest finds the damage, so the result is a refusal and never a wrong file.
- An empty file is complete at once.

## Depth

DEPTH status DEEP. Centralizes artifact retrieval for model weights and tokenizer files, with resumable spans, digest verification before use, and a transport seam for tests.

## Grill Log

- **Q:** Why is the folder keyed by digest and not by address?
  **A:** A file that changes upstream has another digest, so it can neither be taken for the old one nor continue its unfinished form. **Status:** RESOLVED
- **Q:** Why spans and not one long answer?
  **A:** Memory stays at one span, and an interruption loses at most one span. **Status:** RESOLVED
- **Q:** Why is the transport an argument?
  **A:** Every rule about interruptions and wrong answers is tested without a network. **Status:** RESOLVED
- **Q:** Why digest a cached file again on every call?
  **A:** Files on disk can be damaged, and the digest costs under a second per GB on the reference machine. **Status:** RESOLVED

## Referenced by

[[Models]]
