---
type: test
path: "@root/test/Kit/ArtifactFetchTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, models, registry, fetch, digest, resume]
---

# ArtifactFetchTest

Qualification suite for artifact retrieval. A published file is used only after its SHA-256 digest is checked, a download resumes where it stopped, and every answer that cannot be trusted is refused by name. The file holds one suite, `ArtifactFetch`, whose cases run against a scripted transport so that no network is used. A case passes when a `Rules` schema accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name, and a result that is true when the claim holds. Digests are compared with published reference values written out in the test, on both sides of the in-process limit of 16 MiB. A scripted transport records each span it was asked for, so resumption is checked by the requests themselves. A call that must be refused returns an error whose kind and message name the cause.

## Claims

| Group | Claims |
| ----- | ------ |
| Digests | Digests agree with the published reference values for files just below and just above the in-process limit |
| Resumption | A download resumes at the size of the unfinished file, and the spans it asks for are 8 MiB from that offset |
| Whole answers | A server that ignores spans answers the whole file, which replaces the unfinished one |
| Missing offsets | An offset the server does not have discards the unfinished file and starts again once |
| Changing totals | A total that changes between spans is refused, and the unfinished file is not moved into place |
| Cache | A cached file with a matching digest needs no transport; a damaged cached file is removed and fetched again |
| Empty files | An empty file is complete at once, with its reference digest |

## Refusals

Each call below must be refused. A call that is accepted is listed as `accepted:` with its name, and a refusal with another kind or message is listed with the message it gave.

| Call | Refusal |
| ---- | ------- |
| A digest that is shorter than, longer than, or not 64 hexadecimal digits | Refused with `InvalidArgument`, naming the digest |
| An address that is not `https` | Refused with `InvalidArgument`, naming the address |
| A name with a path separator, an empty name, or a name that is `.` or `..` | Refused with `InvalidArgument`, naming the name |
| A file whose digest does not match after the last span | Refused with `IntegrityFailure`, and no file is left at the final path |

## Scope

- The artifact rules are in [[src/Kit/Models/Registry/Fetch]], and the digest is in [[src/Kit/Core/Platform/Digest]].
- The error kinds are in [[src/Kit/Core/Errors/Error]].

## Grill Log

- **Q:** Why are reference digests written out rather than computed?
  **A:** A value computed by the code under test would share its faults. _Rationale:_ the claims check the digest's meaning, not the code's arithmetic. _Rejected:_ deriving expected digests from the same program. **RESOLVED**
- **Q:** Why use a scripted transport and not a local server?
  **A:** The claims concern the order of requests and answers, and a script fixes both. _Rationale:_ each interruption and wrong answer is reproduced exactly, with no timing. _Rejected:_ a live server, which would make the claims depend on the network. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Models/Registry/Fetch]]
