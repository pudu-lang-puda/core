---
type: module
path: "@root/src/Kit/Core/Platform/Digest.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, core, platform, digest]
aliases: [Digest, Kit.Core.Platform.Digest]
---

# Digest

> /** @Kit.Core.Platform.Digest — SHA-256 of a file in memory that does not grow with the file */

## Purpose

Computes the lowercase hexadecimal SHA-256 digest of a file path. Small files are digested in the process. Large files are digested by the host's own digest program, so the file is streamed by the system and never held whole in memory.

## Interface

### Signatures

```pudu
export fn ofFile(path: Str) -> Fallible[Str]
```

### Governance

- The digest programs of each `HostOs` come from one `const` factory table (`TOOLS`), tried in order. Each entry holds the program, the arguments that precede the path, and the output line that carries the digest.
- Programs are named by absolute path where the system fixes one. The file is passed as an argument and never through a shell.

## Algorithm

1. Refuse an empty path (`InvalidArgument`) and a missing file (`IoFailure`).
2. Files up to 16 MiB are read and digested in the process.
3. Larger files go to the first program in `TOOLS` that answers with 64 hexadecimal digits.
4. With no program available, refuse with `UnsupportedOperation`.

## Negative Logic (Prohibited Paths)

- Do NOT read a large file whole into memory.
- Do NOT accept program output that is not exactly 64 hexadecimal digits.
- Do NOT pass a path that a program could read as an option.

## Edge Cases

- Relative paths receive a `./` prefix so that a leading dash is never read as an option.
- The leading backslash that a program prints for escaped file names is dropped before the digest is read.
- The result is always lowercase.

## Depth

DEPTH status DEEP. Bounds the memory cost of verifying a file to the size of one read buffer for the in-process path and to zero for the program path, while keeping the in-process path for small files and for hosts without a digest program.

## Grill Log

- **Q:** Why not digest large files in the process?
  **A:** The runtime's digest takes the whole content at once. Digesting a 256 MiB file peaked at 1.7 GB of memory, so a 1 GB file would exhaust an 8 GB machine. The system program digested 512 MiB in 0.32 s with 1.7 MB of memory. Rejected: SHA-256 rounds written in the language, which are orders of magnitude slower. **Status:** RESOLVED

- **Q:** Why keep the in-process path at all?
  **A:** Small files need no process start, and the in-process path covers systems that have no digest program. **Status:** RESOLVED

## Linkage

- **Requires:** `Std.Io`, `Std.Process`, [[Host]], [[Error]]
- **Consumed by:** [[Binary]], [[Fetch]]

## Referenced by

[[Binary]]
[[Fetch]]
