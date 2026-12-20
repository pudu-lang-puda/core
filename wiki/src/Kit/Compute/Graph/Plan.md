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

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`.
- **Consumed by:** `test/Kit/ComputeTest`.

## Algorithm

- `node` looks up fusibility from a const `FUSIBLE` map keyed by `OpKind` (`BinaryOp` and `UnaryOp` are fusible).
- `compile` scans nodes in topological order, merging consecutive fusible nodes when the current node consumes the immediately preceding node and no non-fusible boundary intervenes. Peak memory excludes eliminated intermediate buffers inside a fused group.

## Negative Logic (Prohibited Paths)

- Do not fuse reductions, matmuls, or transfers into elementwise chains.

## Depth

DEPTH DEEP. Pure functional compiler pass with deterministic fusion and memory accounting.

## Grill Log

- **Q:** Should `fusible` be derived from `OpKind` via a const map?
  **A:** Yes; `FUSIBLE` maps each `OpKind` to its fusibility boolean without an if-ladder. _Rationale:_ obeys the Kind factory law. _Rejected:_ branching on `OpKind`. **RESOLVED**

## Referenced by

[[src/Kit/Compute/_MOC]] · [[test/Kit/ComputeTest]]
