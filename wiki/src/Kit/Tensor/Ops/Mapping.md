---
type: module
path: "@root/src/Kit/Tensor/Ops/Mapping.pudu"
fidelity: Active
subsystem: "[[Tensor]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, tensor, ops, mapping, vmap]
aliases: [Mapping, Kit.Tensor.Ops.Mapping]
---

# Mapping

> `@Kit.Tensor.Ops.Mapping`: a function of several tensors applied once per position of one axis of each.

## Purpose

`over` calls a function once for every position of the mapped axes and stacks the answers along a chosen axis. An input with no axis is passed whole on every call. The answers must share one shape.

## Interface

### Signatures

```pudu
export type ManyFn = Attempt[Array[Tensor], Tensor]

export fn over(f: ManyFn, inputs: &Array[Tensor], axes: &Array[Option[Int]], joined: Int) -> Fallible[Tensor]
```

### Governance

- One axis entry is required per input, or the call is refused with `InvalidArgument`.
- Every mapped axis must have the same extent, or the call is refused with `ShapeMismatch`.
- At least one mapped position is required.
- Answers with different shapes are refused with `ShapeMismatch`.

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Kit.Core.Types.Shape`, `Kit.Tensor.Layout.Transform`, `Kit.Tensor.Layout.View`, `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** [[src/Kit/Tensor/Ops/FinalCompat]], [[test/Kit/FunctionTransformTest]].

## Grill Log

- **Q:** Why does `over` take an option per input rather than one axis?
  **A:** Some inputs are shared across positions and must not be split. _Rationale:_ one call maps weights and data together. _Rejected:_ mapping every input along one axis. **RESOLVED**
- **Q:** Why stack the answers along a named axis?
  **A:** The caller decides where the mapped axis lands in the result. _Rationale:_ the same function serves a batch at axis zero and any other layout. _Rejected:_ always stacking at the front. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/_MOC]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
- [[test/Kit/FunctionTransformTest]]
