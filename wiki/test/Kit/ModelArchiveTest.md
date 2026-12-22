---
type: test
path: "@root/test/Kit/ModelArchiveTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, interop, gguf, archive, blocks, value]
---

# ModelArchiveTest

Qualification suite for model archives. An archive written by an independent writer is read in full, block encodings are compared with the bytes of an independent reference, an archive that is read and written again gives the same bytes, and every damaged archive is refused by name. The file holds one suite, `ModelArchive`, whose cases run on in-memory bytes, so that no file is read from disk. A case passes when a `Rules` schema accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name, and a result that is true when the claim holds. The archive bytes for the read claims are built by a writer that is independent of the package, and the block reference bytes are written out in the test, taken from a separate C program that follows the format's rules, not from another published writer. A call that must be refused returns an error whose kind and message name the cause.

## Claims

| Group | Check |
| ----- | ----- |
| Archive read | Every metadata kind reads to its value, in order, with `general.alignment` 64; `metadataOf` finds `a.flag` and gives nothing for `b` |
| Archive read | A list nested 16 levels deep is read, and the archive holds one metadata pair |
| Whole encodings | An F16 tensor of shape [3] reads as 1.5, -0.0, 65504.0, from the independent archive |
| Whole encodings | An F32 tensor of shape [] reads as 2.5, from the independent archive |
| Whole encodings | An I8 tensor of shape [1, 2] reads with that shape and values -128 and 127, from the independent archive |
| Whole encodings | F64, F32, BF16, I16, I32 and I64 values are written and read back with this package, and keep their extremes, with alignment 32 |
| Block encodings | Q8_0 decoded values lie within 0.0104 and 0.0159 of the source values in the two blocks |
| Block encodings | Q4_0 decoded values lie within 0.3255 and 0.5 of the source values in the two blocks |
| Block encodings | Q8_0 encoding of the 64 source values gives the reference bytes |
| Block encodings | Q4_0 encoding of the 64 source values gives the reference bytes |
| Block encodings | An all-zero block encodes and decodes to zeros in Q4_0 and in Q8_0 |
| Round trip | The archive is read and every tensor is written back with its kind, and the output equals the archive bytes |

## Refusals

Each call below must be refused. A call that is accepted is listed as `accepted:` with its name, and a refusal with another kind or message is listed with the message it gave.

| Call | Error kind | Message must contain |
| ---- | ---------- | -------------------- |
| Every prefix of the archive shorter than 600 bytes | Not checked, any error counts | (none) |
| An unknown kind, `13` | `CorruptArtifact` | `kind 13` |
| A truth value of `2` | `CorruptArtifact` | `truth value` |
| Text that is not UTF-8 | `CorruptArtifact` | `UTF-8` |
| A list longer than the archive | `CorruptArtifact` | `more elements` |
| A count above every possible size | `CorruptArtifact` | `above every possible size` |
| A list nested 17 levels deep | `CorruptArtifact` | `deep` |
| Another magic, `GGUX` | `CorruptArtifact` | `magic` |
| Version 1 | `CorruptArtifact` | `version` |
| The other byte order, whose version is not 2 or 3 | `CorruptArtifact` | `version` |
| More tensors than the bytes hold | `CorruptArtifact` | `ends at` |
| A tensor name given twice | `CorruptArtifact` | `twice` |
| A metadata key given twice | `CorruptArtifact` | `twice` |
| A tensor off its alignment | `CorruptArtifact` | `cannot lie` |
| A tensor that ends after the archive | `CorruptArtifact` | `ends after` |
| A tensor whose encoding, 12, has no decoder | `UnsupportedDType` | `12` |
| An absent tensor, `none` | `InvalidArgument` | `none` |
| An odd alignment, 12 | `InvalidArgument` | `multiple of 8` |
| A U8 value of 256 | `InvalidArgument` | `U8` |
| A list of mixed kinds | `InvalidArgument` | `Text` |
| A tensor name of 65 bytes | `InvalidArgument` | `64 bytes` |
| A Q8_0 tensor of shape [32, 2], rows that do not fill blocks | `ShapeMismatch` | `blocks of 32` |
| A tensor of five dimensions | `ShapeMismatch` | `4 dimensions` |
| A block encoding given a NaN in its values | `InvalidArgument` | `finite` |
| An absent file, `no/such/file` | `IoFailure` | `no/such/file` |

## Scope

- The archive rules are in [[src/Kit/Interop/Gguf/Archive]], the metadata values are in [[src/Kit/Interop/Gguf/Value]], and the block encodings are in [[src/Kit/Interop/Gguf/Blocks]].
- The header rules are in [[src/Kit/Interop/Gguf/Format]].
- The error kinds are in [[src/Kit/Core/Errors/Error]].

## Grill Log

- **Q:** Why is the archive built by an independent writer and not by the package?
  **A:** A writer that shares the package's faults would make the read claims agree with a wrong reading. _Rationale:_ the claims check the layout the format defines. _Rejected:_ reading back what the package itself wrote as the only check. **RESOLVED**
- **Q:** Why are block reference bytes written out rather than computed?
  **A:** A value computed by the code under test would share its rounding faults. _Rationale:_ equal bytes to other writers are the claim. _Rejected:_ deriving expected bytes from the same program. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Interop/Gguf/Archive]]
