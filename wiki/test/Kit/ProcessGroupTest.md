---
type: test
path: "@root/test/Kit/ProcessGroupTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, distributed, process, sockets, collectives, frames]
---

# ProcessGroupTest

Qualification suite for the process group. Ranks run on threads over real sockets, and three real processes start from the test itself. The file holds one suite, `ProcessGroup`, with one test case. That case passes when a `Rules` schema accepts the collected facts. Each claim in `claims()` is run on its own, and each unusable call in `accepted()` is tried on its own.

## Principle

Collective claims use small whole numbers, so every combined value is worked out by hand. Rank `r` holds `[r + 1, 10 * (r + 1)]`. For three ranks that is `[1, 10]`, `[2, 20]`, and `[3, 30]`. The bit-for-bit claim is different: it uses 999 sine values for each rank, with three ranks, and compares the group's result with the in-process collective by exact equality in Float32.

Each group uses its own name, so two test groups on one machine never join each other. Every host listens on the loopback address and binds port zero, and the test reads back the real port.

## Facts

The facts are a `GroupFacts` record with two fields.

| Field | Holds |
| ----- | ----- |
| `broken` | One entry for each claim that does not hold. An entry reads `not so: <claim>` when the claim is false, or `<claim> failed: <message>` when the claim could not be run. |
| `accepted` | One entry for each unusable call that was not refused with the expected kind and words. An entry reads `accepted: <call>`, or `<call> was refused with: <message>`. |

## Claims

One row for each `Claim` in `claims()`. The silent peer's patience is long because on a slow machine a healthy member that misses it would be named in place of the silent one. A mismatch prints the kind, the words, and the error that was seen.

| Claim | Checks |
| ----- | ------ |
| collectives of three ranks | Sum, mean, max, all-gather, and broadcast from rank 1 give `[6, 60]`, `[2, 20]`, `[3, 30]`, `[1, 10, 2, 20, 3, 30]`, and `[2, 20]`. A barrier then returns at every rank. |
| stores of three ranks | `reduceStore` with mean gives `w` the value `[2, 20]` and `b` the value `[3, 30]`. The names stay in the order `w`, `b`. |
| the bits of the collectives inside one process | Mean and sum over 999 sine values per rank, with three ranks, equal the in-process collectives in Float32, bit for bit. |
| a large tensor | Broadcast from rank 1 of 131072 Float32 values, half a megabyte, across two ranks, arrives equal at rank 0. |
| a group of one | Mean of one rank returns the rank's own tensor. |
| wanted and free ranks | A process that asks for rank 2 gets it, even though it arrives before a process that asks for nothing. That process gets rank 1. |
| a barrier waits for the last rank | Rank 2 sleeps 300 ms before its second barrier. Every rank's second barrier returns at least 250 ms after its first. |
| a closed peer | Rank 2 closes after the first barrier. Ranks 0 and 1 are refused with `PeerLost`, and the words `rank 2`, at both an all-reduce and a barrier. |
| a closed rank zero | Rank 0 closes after the first barrier. Ranks 1 and 2 are refused with `PeerLost`, and the words `rank 0`. |
| a silent peer | Rank 2 sleeps 4500 ms, with a patience of 3000 ms. Ranks 0 and 1 are refused with `PeerLost`, and the words `rank 2`. |
| an absent peer | Two of three processes join a group with a patience of 600 ms. Both are refused with `PeerLost` and the words `2 of 3`, and the wait is under 10 s. |
| calls that disagree | Wrong operation, shape, dtype, axis, source, store name, and a tensor where none is expected are refused at every rank with the same kind. A correct collective afterwards still gives the hand-worked values. |
| strangers | Noise, a process with another group name, another size, or a taken rank is refused. The group still forms with ranks 0, 1, and 2. |
| a frame | A share with a tensor is packed, then read back with an equal header and an equal tensor. |
| three processes | Rank 0 runs in the suite, and two worker processes are started from this file with `--worker <port> <rank>`. Both workers run the collectives and exit with status 0. |

## Refusals

One row for each entry of `accepted()`. Each row names the error kind that must come back and the words that its message must contain.

| Unusable call | Error kind | Words |
| ------------- | ---------- | ----- |
| no name | `InvalidArgument` | `DIST0201` |
| no host | `InvalidArgument` | `DIST0202` |
| a port too large | `InvalidArgument` | `DIST0203` |
| no processes | `InvalidArgument` | `DIST0204` |
| a rank outside the group | `InvalidArgument` | `DIST0205` |
| no patience | `InvalidArgument` | `DIST0206` |
| opening as rank one | `InvalidArgument` | `rank 0` |
| joining as rank zero | `InvalidArgument` | `rank 0` |
| joining with no port | `InvalidArgument` | `port` |
| noise instead of a frame | `CorruptArtifact` | `start` |
| a header of 65537 bytes | `CorruptArtifact` | `65537` |
| a header that is not JSON | `CorruptArtifact` | `not JSON` |
| a header without its fields | `CorruptArtifact` | `incomplete` |
| a payload of another size | `CorruptArtifact` | `12 bytes` |
| a payload that ends early | `PeerLost` | `closed` |

## Diagnostic

A failed claim is listed in `broken` with its name and, when the claim could not run, the message of the error. A refused call that was accepted, or refused with another kind or other words, is listed in `accepted` with its name and the message it got. The test prints each of these lines to the error output before it reports the suite result. A test that cannot start its sockets reports the message of the error.

## Scope

- The group is in [[src/Kit/Distributed/Process/Group]], and its frames are in [[src/Kit/Distributed/Process/Frame]].
- The collectives are in [[src/Kit/Distributed/Process/Collective]], and the in-process reference is in [[src/Kit/Distributed/Collectives/Comm]].
- The options and their checks are in [[src/Kit/Distributed/Config/Group]] and [[src/Kit/Distributed/Schemas/Group]].
- The error kinds are in [[src/Kit/Core/Errors/Error]].

## Grill Log

- **Q:** Why compare with the in-process collectives bit for bit rather than within a tolerance?
  **A:** The star combines shares in rank order, as the in-process collectives do, so any difference is a fault. _Rationale:_ exact equality catches a change in the order of combination. **RESOLVED**
- **Q:** Why start three real processes, when threads cover most of the claims?
  **A:** Threads share one address space and cannot show a fault in the framing or in the sockets between processes. _Rationale:_ the processes check the wire format end to end. **RESOLVED**
- **Q:** Why must a refused call leave the group usable?
  **A:** Rank zero reads every share before it judges them, so no connection is left out of step. _Rationale:_ the test runs a good collective after the refusal and checks its value. **RESOLVED**
- **Q:** Why does the test name the lost, silent, and absent peers at every rank?
  **A:** Members wait twice the patience, so they hear the lost rank from rank zero. _Rationale:_ every rank reports the same rank, so the test checks each one. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Distributed/Process/Group]]
- [[src/Kit/Distributed/Process/Frame]]
- [[src/Kit/Distributed/Process/Collective]]
- [[src/Kit/Distributed/Config/Group]]
- [[src/Kit/Distributed/Schemas/Group]]
