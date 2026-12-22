---
type: module
path: "@root/src/Kit/Distributed/Process/Frame.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, process, frames, wire]
aliases: [Frame, Kit.Distributed.Process.Frame]
---

# Frame

> `@Kit.Distributed.Process.Frame`: one message between two processes, written to and read from a connection.

## Purpose

A frame carries one message of a process group: a greeting, an answer, a share of a tensor, a refusal, or the news that a process was lost. The frame is the only wire format of the group. It reads and writes bytes and refuses anything that does not match the format. It never trusts a length that the sender announces.

## Interface

### Signatures

```pudu
export type Kind = Hello | Welcome | Share | Answer | Refusal | Lost
export type Collective = AllReduce | Broadcast | AllGather | Barrier
export type Call = { collective: Collective, op: ReduceOp, source: Int, axis: Int, label: Str }
export type Header = { kind: Kind, call: Option[Call], rank: Int, size: Int, note: Str, fault: Option[ErrorKind], dtype: Option[DType], shape: Array[Int] }
export type Frame = { header: Header, tensor: Option[Tensor] }

export fn plain(kind: Kind) -> Header
export fn carrying(header: Header, tensor: Option[Tensor]) -> Frame
export fn describe(call: &Call) -> Str
export fn pack(frame: &Frame) -> Fallible[Bytes]
export fn post(connection: &Net.Connection, packed: &Bytes, expires: Int) -> Fallible[()]
export fn send(connection: &Net.Connection, frame: &Frame, expires: Int) -> Fallible[()]
export fn receive(connection: &Net.Connection, expires: Int) -> Fallible[Frame]
export fn after(millis: Int) -> Int
export fn left(expires: Int) -> Int
```

The fields of `Call` are `collective`, `op`, `source`, `axis`, and `label`. `op` is used by `AllReduce`, `source` by `Broadcast`, `axis` by `AllGather`. `label` names what the tensor is, such as a parameter's name, and it is empty when there is none.

### Layout

A frame is these parts, in this order:

1. four magic bytes that name the format,
2. a 32-bit little-endian header length,
3. a 64-bit little-endian payload length,
4. the header, as JSON, with the length from part 2,
5. the tensor's elements, in their own dtype, with the length from part 3.

A frame without a tensor has no dtype, an empty shape, and a payload length of zero.

### Governance

- `expires` is a monotonic time in nanoseconds. It is the deadline for the whole frame, not for each read.
- A wrong magic, a header longer than 64 KiB, a header that is not valid JSON for the header type, or a payload length that is not the size of `dtype` times the product of `shape`, is refused with `CorruptArtifact`.
- A connection that is closed, or that stays silent past `expires`, is refused with `PeerLost`.
- Memory grows only with bytes that arrive. The reader never allocates a buffer as large as a length the sender announces. It reads in pieces, and it stops at the deadline.
- `pack` returns the bytes of a frame, so that one frame can go to several processes. It refuses a header longer than 64 KiB with `InvalidArgument` before any byte is produced.
- `post` writes packed bytes before `expires`. If the deadline has already passed, it refuses with `PeerLost` and writes nothing.
- `send` is `pack` followed by `post`.
- `plain(kind)` gives a header of that kind with no call, rank -1, size 0, an empty note, no fault, no dtype, and an empty shape.
- `carrying(header, tensor)` copies the dtype and shape of the tensor into the header. With no tensor, the header is kept as given.
- `describe(&call)` says the collective in words, such as `all-reduce Sum`, and adds the label in backticks when it is not empty. The words come from a const table, `PHRASES`, keyed by `Collective`.
- `after(millis)` is the monotonic time that many milliseconds from now.
- `left(expires)` is the whole number of milliseconds until `expires`. It is zero once the deadline has passed, and at least one while the deadline lies ahead.

### Linkage

- **Requires:** [[src/Kit/Core/Types/DType]] (`DType`), [[src/Kit/Core/Errors/Error]] (`ErrorKind`, `CorruptArtifact`, `PeerLost`), [[src/Kit/Distributed/Config/Topology]] (`ReduceOp`), and the connection type of the networking unit.
- **Consumed by:** [[src/Kit/Distributed/Process/Group]] and [[src/Kit/Distributed/Process/Collective]].
- **Consumed by tests:** [[test/Kit/ProcessGroupTest]].

## Algorithm

1. `pack` builds the header JSON, refuses a header longer than 64 KiB, and encodes the elements of the tensor. It joins the magic, the two lengths, the header, and the elements into one byte sequence.
2. `post` writes that byte sequence before the deadline. `send` runs `pack`, then `post`.
3. `receive` reads the magic and refuses another one with `CorruptArtifact`.
4. `receive` reads the header length and refuses a length above 64 KiB before it reads the header.
5. `receive` reads the header, parses it, and refuses a header that is not valid.
6. `receive` reads the payload length, then checks it against `dtype` and `shape`. A frame without a dtype must have a payload length of zero.
7. `receive` reads the payload in pieces and builds the tensor from the bytes in the dtype of the header.

## Negative Logic (Prohibited Paths)

- Do NOT allocate the payload from the announced length before the bytes arrive.
- Do NOT read a header longer than 64 KiB. Such a header is refused before any of it is parsed.
- Do NOT convert the elements to another dtype on the wire. Each element travels in its own dtype.
- Do NOT use a wall clock for `expires`. A clock that jumps would move the deadline.

## Edge Cases

- A header of exactly 64 KiB is read. A header one byte longer is refused.
- A frame with a tensor of zero elements has a payload length of zero and is accepted.
- A connection that closes half way through a frame is refused with `PeerLost`, not with `CorruptArtifact`.
- A frame whose magic is right but whose payload length is one byte too long is refused with `CorruptArtifact`.

## Depth

DEPTH DEEP. The byte layout, the size limits, and the deadline live here. Deletion test: each caller of the group would read raw bytes, and each would need its own limit on the header and its own check of the payload size. A bad length would then reach an allocation in one of them.

## Grill Log

- **Q:** Why does the header come before the elements?
  **A:** The header states the kind, the dtype, and the shape, so the reader knows the size of the elements before it reads them. _Rationale:_ the payload length can be checked against the shape at once. **RESOLVED**
- **Q:** Why a limit of 64 KiB on the header?
  **A:** A header holds a few fields and a short note. A limit stops a peer from making the reader hold a large header. _Rationale:_ the check runs before the JSON is parsed. **RESOLVED**
- **Q:** Why is the deadline for the whole frame?
  **A:** A peer that sends one byte each second would hold a read open for ever if each read had its own deadline. _Rationale:_ one deadline per frame bounds the wait of every read. **RESOLVED**
- **Q:** Why is memory tied to the bytes that arrive?
  **A:** A length in the frame is only a claim from the peer. _Rationale:_ growing the buffer as bytes arrive keeps memory bounded by what the peer really sends. **RESOLVED**

## Referenced by

- [[src/Kit/Distributed/Process/Group]]
- [[src/Kit/Distributed/Process/Collective]]
- [[test/Kit/ProcessGroupTest]]
