---
type: module
path: "@root/src/Kit/Autograd/Graph/NodeMeta.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, graph, metadata, node]
aliases: [NodeMeta, Kit.Autograd.Graph.NodeMeta]
---

# NodeMeta

> `@Kit.Autograd.Graph.NodeMeta`: Autograd graph node metadata inspection, producer edge traversal, input gradient buffer allocation, gradient layout enforcement, and threading policy configuration.

## Purpose

Exposes portable inspection and policy helpers over recorded `Kit.Autograd.Graph.Tape` nodes: `NodeMetadata` summaries (`metadata`), upstream producer edge resolution (`nextFunctions`), node gradient-tracking queries (`requiresGrad`), zero-initialized per-input gradient buffer allocation (`inputGradBuffers`), gradient layout and dtype/device policy enforcement (`enforceGradLayoutPolicy`), and engine multithreading policy selection (`ThreadingPolicy`, `setMultithreadingEnabled`).

## Interface

### Signatures

```pudu
export type NodeMetadata = { nodeId: Int, opName: Str, inputCount: Int, requiresGrad: Bool } derives Show, Ord, Encode, Decode
export type NextFunction = { inputIndex: Int, varId: Int, producerNodeIndex: Int, opName: Str } derives Show, Ord, Encode, Decode
export type ThreadingPolicy = { multithreadingEnabled: Bool } derives Show, Ord, Encode, Decode

export fn metadata(node: &Node) -> NodeMetadata
export fn nextFunctions(tape: &Tape, node: &Node) -> Array[NextFunction]
export fn requiresGrad(node: &Node) -> Bool
export fn inputGradBuffers(node: &Node) -> Result[Array[Option[Tensor]], KitError]
export fn enforceGradLayoutPolicy(grad: &Tensor, reference: &Tensor) -> Result[Tensor, KitError]
export fn setMultithreadingEnabled(enabled: Bool) -> ThreadingPolicy
```

### Governance

- Lives in `autograd` tier `Graph`; imports only `Std.*`, `Kit.Core.*`, `Kit.Tensor.*`, and `Kit.Autograd.Graph.*`.
- `metadata` derives `opName` through `Kit.Autograd.Graph.Op.info` (backed by its `const` factory table).
- `nextFunctions` resolves each node input against `tape.nodes` in order, returning `producerNodeIndex = -1` with `"leaf"` or `"constant"` when no recorded node produced the variable.
- `inputGradBuffers` allocates a zero tensor matching shape, dtype, and device for each tracked input and `None` for untracked inputs.
- `enforceGradLayoutPolicy` refuses shape or device mismatches with `ShapeMismatch` or `InvalidArgument`, then aligns dtype and contiguous row-major layout to `reference`.

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Tensor.Construct.Create`, `Kit.Tensor.Storage.Tensor`, `Kit.Autograd.Graph.Op`, `Kit.Autograd.Graph.Tape`.

## Negative Logic (Prohibited Paths)

- `enforceGradLayoutPolicy` must refuse mismatched shapes or devices instead of silently reshaping or migrating devices.
- `inputGradBuffers` must not allocate gradient buffers for untracked constant inputs.
- `setMultithreadingEnabled` must not mutate hidden global state; it returns a pure value-semantic `ThreadingPolicy`.

## Depth

DEPTH DEEP. Complete tape-node metadata inspection, graph edge resolution, gradient buffer allocation, and layout/threading policies at the `Graph` tier.

## Grill Log

- **Q:** How should `nextFunctions` represent inputs that were not produced by an earlier tape node (leaves and constants)?
  **A:** Return `NextFunction{inputIndex, varId, producerNodeIndex: -1, opName: "leaf" | "constant"}` based on `input.tracked`. _Rationale:_ keeps the result array aligned 1:1 with `node.inputs` without losing input slot indices or requiring sentinel node objects. _Rejected:_ omitting leaf inputs from the returned array. **RESOLVED**
- **Q:** What should `enforceGradLayoutPolicy` enforce versus normalize?
  **A:** Refuse differing shapes (`ShapeMismatch`) or differing devices (`InvalidArgument`), then cast to `reference.dtype` and materialize contiguous row-major storage preserving `reference.device`. _Rationale:_ catches structural bugs at the boundary while ensuring gradient accumulation sees canonical dtype and contiguous layout. _Rejected:_ silently broadcasting mismatched gradient shapes. **RESOLVED**
- **Q:** How should `setMultithreadingEnabled` be modeled in a pure value-semantic autograd graph tier?
  **A:** Return a `ThreadingPolicy` record carrying `multithreadingEnabled: Bool`. _Rationale:_ matches `GradModeState` and `DualLevelState` in `Kit.Autograd.Engine.ForwardAdApi`, avoiding hidden global flags. _Rejected:_ mutating a process-wide static boolean. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
