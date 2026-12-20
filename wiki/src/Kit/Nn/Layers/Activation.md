---
type: module
path: "@root/src/Kit/Nn/Layers/Activation.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, nn, layers, activation]
aliases: [Activation, Kit.Nn.Layers.Activation]
---

# Activation

> `@Kit.Nn.Layers.Activation`: stateless activation modules dispatched through a const table.

## Purpose

Wraps the recorded pointwise activations of `Kit.Autograd` as parameter-free modules. The closed `Kind` enum keys a const table of prebuilt steps, so adding an activation adds one table entry and one step function, never a branch in forward code.

## Interface

### Signatures

```pudu
export type Kind =
  | Identity
  | Relu
  | Sigmoid
  | Tanh
  | Silu
  | Gelu

export const ALL: Array[Kind]
export fn create(kind: Kind, name: Str) -> Result[Module, KitError]
export fn relu(name: Str) -> Module
export fn sigmoid(name: Str) -> Module
export fn tanh(name: Str) -> Module
export fn silu(name: Str) -> Module
export fn gelu(name: Str) -> Module
export fn identity(name: Str) -> Module
```

### Governance

- `STEPS` is the const table keyed by `Kind` holding prebuilt step functions; `create` reads it and fails with `UnsupportedOperation` only if the table is incomplete.
- Every step is parameter free and records through the autograd ops for its activation; `Identity` changes neither tape nor variable.
- `Silu` and `Gelu` use the recorded composites; `Gelu` is the tanh approximation.
- Every activation preserves shape and dtype.

### Linkage

- **Requires:** [[Kit]], [[Arith]], [[Composite functions]], [[Tape]], [[Var]], [[Error]], [[Store]].
- **Consumed by:** [[Attention]] and callers building sequential models.

## Algorithm

1. `create` looks up `kind` in `STEPS` and builds a module with an empty store and the found step.
2. Each step takes the call's pass and input, applies the recorded activation to the pass tape, and returns the updated pass and output.
3. Convenience constructors call `create` with the corresponding kind and answer the module; the table is complete, so the defensive failure path is unreachable.

## Negative Logic (Prohibited Paths)

- Do NOT branch on the activation kind inside a step; the table owns dispatch.
- Do NOT add parameters to activation modules.
- Do NOT compute activations from raw kernels; use recorded operations so gradients flow.

## Edge Cases

- `Relu` has subgradient zero at the input zero point, inherited from its positive mask rule.
- Inputs of any rank pass through unchanged in shape.
- An empty tensor passes through each activation with no elements to transform.

## Depth

DEPTH SHALLOW. One enum, one table, and one-line steps. Deletion test: sequential model builders would duplicate closure boilerplate and kind dispatch.

## Grill Log

- **Q:** Why include `Identity`? **A:** It gives callers an explicit no-op kind for configured activation slots. _Rationale:_ avoiding optional fields in configs. _Rejected:_ omitting it and special-casing. **RESOLVED**

## Variants

- Rejected: a mutable activation registry; a const table is closed and exhaustive.

## Referenced by

[[Attention]] · [[Kit.NnTest]]
