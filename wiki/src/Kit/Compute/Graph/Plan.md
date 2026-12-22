---
type: module
path: "@root/src/Kit/Compute/Graph/Plan.pudu"
fidelity: Active
subsystem: "[[Execution abstractions]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, compute, graph, fusion]
aliases: [Plan, Execution Graph, Fusion]
---

# Plan

> `@Kit.Compute.Graph.Plan`: execution graph IR, vertical elementwise fusion pass, and liveness-based peak buffer estimation.

## Purpose

Models sequences of compute operations as a directed graph, fuses contiguous fusible elementwise chains into single kernel launch groups (eliminating intermediate global memory writes), and computes peak buffer bytes across the schedule.

## Interface

### Signatures

```pudu
export type OpKind = | BinaryOp | UnaryOp | MatmulOp | ReduceOp | SoftmaxOp | TransferOp derives Show, Ord, Encode, Decode
export type GraphNode = { id: Int, kind: OpKind, inputs: Array[Int], outputBytes: Int, fusible: Bool } derives Show, Ord, Encode, Decode
export type FusedGroup = { id: Int, nodeIds: Array[Int], fused: Bool } derives Show, Ord, Encode, Decode
export type ExecutionPlan = { nodes: Array[GraphNode], groups: Array[FusedGroup], peakBytes: Int, fusedCount: Int } derives Show, Ord, Encode, Decode

export fn node(id: Int, kind: OpKind, inputs: Array[Int], outputBytes: Int) -> GraphNode
export fn compile(nodes: &Array[GraphNode]) -> ExecutionPlan
```

### Linkage

- **Requires:** `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`.
- **Consumed by:** `test/Kit/ComputeTest`, `test/Kit/GraphPlanTest`.

## Algorithm

- `node` looks up fusibility from a const `FUSIBLE` map keyed by `OpKind` (`BinaryOp` and `UnaryOp` are fusible).
- `compile` first counts readers: each value's count is the number of distinct nodes that read it, so one node that reads a value twice counts once.
- `compile` scans nodes in topological order. A node merges into the group before it only when both are fusible, the node reads the group's last value, and it is that value's only reader. A value with several readers, or with none, is stored.
- Each group has one stored value, its last node's output. Fused intermediates are never written.
- `peakBytes` is the largest total of stored values live during one group. A value lives from its own group to the group of its last reader, or to the end when nothing reads it. Peak memory excludes eliminated intermediate buffers inside a fused group.

## Negative Logic (Prohibited Paths)

- Do not fuse reductions, matmuls, or transfers into elementwise chains.
- Do not fuse a value that a later group reads.

## Depth

DEPTH DEEP. Pure functional compiler pass with deterministic fusion and memory accounting.

## Grill Log

- **Q:** Should `fusible` be derived from `OpKind` via a const map?
  **A:** Yes; `FUSIBLE` maps each `OpKind` to its fusibility boolean without an if-ladder. _Rationale:_ obeys the Kind factory law. _Rejected:_ branching on `OpKind`. **RESOLVED**
- **Q:** Why count readers before fusing?
  **A:** A later reader of a fused intermediate would depend on a value that was never written. Counting readers first keeps every value that another group reads. _Rationale:_ fusion must not remove a buffer that a later group needs. _Rejected:_ fusing on adjacency alone. **RESOLVED**

## Referenced by

[[src/Kit/Compute/_MOC]] · [[test/Kit/ComputeTest]] · [[test/Kit/GraphPlanTest]]
