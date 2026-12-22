---
type: module
path: "@root/src/Kit/Distributed/Process/Collective.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, process, collectives]
aliases: [ProcessCollective, Kit.Distributed.Process.Collective]
---

# Collective

> `@Kit.Distributed.Process.Collective`: `allReduce`, `broadcast`, `allGather`, `barrier`, and `reduceStore` over a process group.

## Purpose

Gives the same collectives as [[src/Kit/Distributed/Collectives/Comm]], but across processes. Each function sends its share through [[src/Kit/Distributed/Process/Group]] and gets the answer back. The combination that rank zero applies is the same one the in-process collectives use, so a result over processes equals the result in one process, bit for bit in Float32.

## Interface

### Signatures

```pudu
export fn allReduce(group: &Group, op: ReduceOp, tensor: &Tensor) -> Fallible[Tensor]
export fn broadcast(group: &Group, source: Int, tensor: Option[Tensor]) -> Fallible[Tensor]
export fn allGather(group: &Group, tensor: &Tensor, axis: Int) -> Fallible[Tensor]
export fn barrier(group: &Group) -> Fallible[()]
export fn reduceStore(group: &Group, op: ReduceOp, store: &Store) -> Fallible[Store]

const COMBINERS: ... // keyed by Collective: how rank zero combines the shares
```

### Governance

- Every function answers `Fallible`.
- `allReduce` combines one tensor from every rank with `op`, and every rank gets the result. Its label is empty.
- `broadcast` takes a tensor only from `source`. Every other rank passes `None`.
- A `source` outside the group is refused locally with `OutOfBounds`. Every rank checks this, so every rank refuses and none sends.
- A source that gives no tensor, or a rank other than the source that gives one, is not refused locally. Each rank sends its share as usual, and rank zero refuses with `InvalidArgument` for all ranks, so no rank waits. The refusal names the rank that broke the rule, such as `rank 1 gives a tensor to a broadcast from rank 0` or `rank 0 broadcasts no tensor`.
- `allReduce` refuses a share whose shape or dtype differs from rank zero's, with `ShapeMismatch` naming the rank. Rank zero makes this decision for all ranks.
- `allGather` refuses a share whose dtype differs from rank zero's, with `ShapeMismatch` naming the rank. Shapes may differ along `axis`.
- `allGather` joins the shares along `axis` in rank order.
- `reduceStore` passes the name of each tensor as the label of its call. Every rank then refuses a store whose names differ from rank zero's, with `InvalidArgument` naming the labels.
- `barrier` returns when the last rank has arrived. No rank passes earlier.
- `reduceStore` runs `allReduce` on every tensor of a store, in name order, and returns a store with the same names.
- In a group of one, every collective answers its own share.
- `COMBINERS` is a const table keyed by `Collective`. It holds how rank zero combines the shares, and it reuses the kernels of [[src/Kit/Distributed/Collectives/Comm]]. No match ladder picks the combiner.

### Linkage

- **Requires:** [[src/Kit/Distributed/Process/Group]] (`exchange`, `Group`), [[src/Kit/Distributed/Process/Frame]] (`Collective`, `Call`), [[src/Kit/Distributed/Collectives/Comm]] (the kernels), [[src/Kit/Distributed/Config/Topology]] (`ReduceOp`), and [[src/Kit/Core/Errors/Error]] (`InvalidArgument`, `OutOfBounds`, `ShapeMismatch`).
- **Consumed by:** the test [[test/Kit/ProcessGroupTest]].

## Algorithm

1. Each function builds a `Call` with its `Collective`, its `ReduceOp`, its `source`, and its `axis`. Unused fields take zero.
2. `broadcast` checks the source range locally. The other checks run at rank zero, on the shares.
3. Each function calls `exchange` with its share and the combiner from `COMBINERS`.
4. Rank zero checks the calls and shapes, then combines the shares. Any refusal reaches every rank.
5. `reduceStore` visits the tensors of the store in name order and calls `allReduce` on each one.

## Negative Logic (Prohibited Paths)

- Do NOT combine shares in arrival order. The result would depend on timing.
- Do NOT answer a shape mismatch from one rank alone. Rank zero decides, so every rank gets the same refusal.
- Do NOT add a default tensor for a rank that gives none. A missing share is refused, not filled with zeros.
- Do NOT write a match ladder over `Collective` to pick the combiner. Use `COMBINERS`.

## Edge Cases

- A group of one returns the rank's own share for every collective.
- A `broadcast` from rank zero to itself in a group of one returns its own tensor.
- An `allGather` of tensors that differ in size along `axis` is joined in rank order, and the axis sizes add up.
- A `broadcast` with `source` set to the group size is refused locally with `OutOfBounds`, and a negative `source` is too.
- A `reduceStore` of an empty store returns an empty store.

## Depth

DEPTH DEEP. The call records, the refusal rules, the rank-zero combiners, and the name order of the store live here. Deletion test: each caller would build its own calls and its own combiner, and two callers could refuse the same bad share with different errors.

## Grill Log

- **Q:** Why does rank zero hold the combiners?
  **A:** Rank zero reads every share in rank order, so it is the one place where the combination order is fixed. _Rationale:_ the result then equals the in-process result, bit for bit. **RESOLVED**
- **Q:** Why is a broadcast with the wrong tensors refused at rank zero and not at each rank?
  **A:** The refusal has to reach every rank, and only the exchange can carry it. Each rank sends its share, whether it holds a tensor or not, so rank zero sees every share and refuses for everyone. _Rationale:_ no rank waits for a share that never comes. **RESOLVED**
- **Q:** Why does `reduceStore` use name order?
  **A:** Every rank must visit the tensors in the same order, or the exchanges would pair the wrong tensors. _Rationale:_ names give one fixed order on every process. **RESOLVED**
- **Q:** Why is `barrier` an exchange and not a separate message?
  **A:** A barrier is an empty exchange. Rank zero answers only after the last share, so no rank passes early. _Rationale:_ one path for every collective keeps the loss handling in one place. **RESOLVED**

## Referenced by

- [[test/Kit/ProcessGroupTest]]
