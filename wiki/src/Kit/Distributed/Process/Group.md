---
type: module
path: "@root/src/Kit/Distributed/Process/Group.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, process, group, sockets]
aliases: [ProcessGroup, Kit.Distributed.Process.Group]
---

# Group

> `@Kit.Distributed.Process.Group`: a group of processes joined over sockets, with ranks given to the members and a star exchange at rank zero.

## Purpose

Lets processes on one machine, or on a trusted network, act as one group. Rank zero listens, the others connect, and every process gets a rank. Each collective is one exchange: every member sends its share to rank zero, and rank zero sends everyone the answer. The sums and the order of the combination match the in-process collectives bit for bit, because the rank order is fixed.

## Interface

### Signatures

```pudu
export type Group = { rank: Int, size: Int, patience: Int, peers: Array[Net.Connection] }
export type Host = { options: GroupOptions, listener: Net.Listener, port: Int }

export fn open(options: GroupOptions) -> Fallible[Host]
export fn gather(host: &Host) -> Fallible[Group]
export fn join(options: GroupOptions) -> Fallible[Group]
export fn close(group: &Group)
export fn exchange(group: &Group, call: Call, share: Option[Tensor], combine: Combine) -> Fallible[Option[Tensor]]
```

### Governance

- `open` checks the options with [[src/Kit/Distributed/Schemas/Group]], then binds the listener. A port of zero picks a free port, and `Host.port` tells which. A listener that cannot be bound, or whose port cannot be read, is refused with `IoFailure`.
- `gather` runs at rank zero only. It waits for the other members until the group is full or until `patience` runs out. It gives a member the rank it wants when that rank is free. Other members get the free ranks in order of arrival.
- A member that asks for a rank of zero, that has another name or another size, or that asks for a taken rank, is refused by name. The refusal is a `Refusal` frame with the reason. The host keeps waiting for the others.
- A new connection has two seconds to send a valid `Hello`. A connection that sends nothing valid in that time, or that sends another kind of frame, is dropped.
- When `patience` runs out, rank zero refuses with `PeerLost`. The error says how many of how many processes joined, such as `only 2 of 3 processes joined`. Every member that had joined is told the same.
- A blocked accept cannot be interrupted. So a watcher connects to the host's own port when the time runs out, and the accept returns.
- `join` refuses rank 0, a group of one, and port 0 with `InvalidArgument`. An address that cannot be resolved is also refused with `InvalidArgument`. Otherwise `join` connects and tries again until `patience` runs out. Then it refuses with `PeerLost`.
- `exchange` is the only collective path. Its `combine` is the rule that rank zero applies to the shares.
- `close` closes every connection and the listener. It is safe to call after a failure.
- Connections are neither encrypted nor authenticated. The name only keeps groups apart. Listen on the loopback address unless the network is trusted.

### Exchange

- A member sends a `Share` frame with the call and its share, then waits for an `Answer` or a `Refusal`.
- Rank zero reads a share from every member before it judges any of them. It then checks that the calls match, that the shapes and dtypes match, and that `combine` succeeds.
- If a check fails, rank zero sends a `Refusal` with the error to every member. The group stays open and usable.
- If all checks pass, rank zero combines the shares in rank order, packs the answer once, and posts the same bytes to each member.
- The patience also covers the time rank zero needs to combine and pack the answer. So the patience must be longer than one combination of the largest tensor.
- If a member is lost or silent, rank zero sends a `Lost` frame to the others with the lost rank, closes the group, and refuses with `PeerLost` naming that rank. Every other member answers `PeerLost` naming the same rank.
- A member that received its answer before a later member was found lost keeps that answer. It learns of the loss at its next call, which fails with `PeerLost` naming the lost rank.
- Members wait twice the patience for the answer. So they hear about a lost process from rank zero first, and not from their own timeout.

### Linkage

- **Requires:** [[src/Kit/Distributed/Config/Group]] (`GroupOptions`), [[src/Kit/Distributed/Schemas/Group]] (checks), [[src/Kit/Distributed/Process/Frame]] (`pack`, `post`, `send`, `receive`), [[src/Kit/Distributed/Config/Topology]] (`ReduceOp`), [[src/Kit/Core/Errors/Error]] (`PeerLost`, `Refusal` faults), and the networking unit for `Net.Connection` and `Net.Listener`.
- **Consumed by:** [[src/Kit/Distributed/Process/Collective]] and the test [[test/Kit/ProcessGroupTest]].

## Algorithm

1. `open` validates the options, binds the listener, and reads the real port.
2. `gather` accepts connections. Each one must send a valid `Hello` with a name, a size, and a wanted rank within two seconds. Anything else is dropped.
3. `gather` checks each `Hello`. A failed check sends a `Refusal` by name and keeps the connection waiting for another attempt.
4. `gather` gives the wanted ranks first. The other members take the free ranks in arrival order.
5. When the group is full, `gather` sends each member a `Welcome` with its rank and the size.
6. `join` connects, sends `Hello`, and reads the `Welcome` for its rank.
7. `exchange` runs the star. Rank zero reads all shares, judges them, combines them in rank order, packs the answer once, and posts it to every member.
8. When a member is lost, rank zero sends `Lost`, closes the group, and every rank refuses with `PeerLost`.

## Negative Logic (Prohibited Paths)

- Do NOT combine shares as they arrive. The order would then depend on timing, and the sums would change.
- Do NOT judge a share before every share has been read. A refusal sent early would leave a member with an unread frame.
- Do NOT let a member time out before rank zero answers. The member would report its own timeout and not the lost rank.
- Do NOT use a ring. A ring sends each share through every member, which costs more and can block when frames are larger than the socket buffers.
- Do NOT bind a public address unless the network is trusted.

## Edge Cases

- A group of one has no peers. Every collective answers its own share, and `close` has nothing to close but the listener.
- A member that joins with a wanted rank already taken is refused by name, and the next free rank is not given to it.
- A member that joins after the group is full is refused, and the host keeps the members it has.
- A process that connects to the host and says nothing is dropped, and does not count as a member.
- Frames larger than the socket buffers pass without deadlock, because every member sends its share while rank zero reads.

## Depth

DEPTH DEEP. The rank assignment, the star exchange, the reading of all shares before judging, the loss handling, and the wait of twice the patience live here. Deletion test: without this module, each collective would open its own sockets, assign its own ranks, and handle its own loss. Two collectives could then disagree on the rank of a process, or one could hang on a lost peer while the others had moved on.

## Grill Log

- **Q:** Why a star and not a ring?
  **A:** A star gives the same answer as the in-process collectives, bit for bit, because the rank order is fixed at rank zero. A ring would combine in a different order. _Rationale:_ the group must match the in-process result exactly. _Cost:_ rank zero carries all the traffic. That is acceptable for processes on one machine. **RESOLVED**
- **Q:** Why do the rank-zero and member sends never deadlock when frames exceed the socket buffers?
  **A:** Every member sends its share while rank zero reads them, so no two processes wait to write at once. _Rationale:_ the star has one reader per member. _Rejected:_ a ring where each member writes before it reads. **RESOLVED**
- **Q:** Why do members wait twice the patience?
  **A:** A member that waits for the same time as rank zero may time out first and report its own fault. Waiting twice lets rank zero detect the lost process, tell the others, and answer first. _Rationale:_ every member hears the same lost rank. **RESOLVED**
- **Q:** Why are all shares read before they are judged?
  **A:** A refusal sent while some shares are unread would leave those members with frames they never read, and the next exchange would start out of step. _Rationale:_ reading everything first keeps every connection in step, so a refused call leaves the group usable. **RESOLVED**
- **Q:** Why does a wanted rank win over arrival order?
  **A:** A process that needs a rank, such as a shard owner, must get it no matter when it arrives. _Rationale:_ the others take the free ranks in order, so the outcome is fixed by the wishes and the arrival order. **RESOLVED**

## Referenced by

- [[src/Kit/Distributed/Process/Collective]]
- [[test/Kit/ProcessGroupTest]]
