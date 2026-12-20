---
type: module
path: "@root/src/Kit/Nn/Layers/Linear.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, nn, layers, linear]
aliases: [Linear, Kit.Nn.Layers.Linear]
---

# Linear

> `@Kit.Nn.Layers.Linear`: the dense affine layer `y = x W + b`.

## Purpose

Builds a dense layer with weight `[inputs, outputs]` and optional bias `[outputs]`. The forward step is the recorded matrix product of the input's last axis with the weight, plus the bias broadcast over the leading axes.

## Interface

### Signatures

```pudu
export fn create(stream: &Stream, name: Str, inputs: Int, outputs: Int, useBias: Bool, dtype: DType) -> Result[(Stream, Module), KitError]
```

### Governance

- `inputs` and `outputs` must be positive (`InvalidArgument`).
- Weight is drawn with `FanInUniform` (fan-in `inputs`, fan-out `outputs`); bias is zeros when present.
- Local parameter names are `weight` and `bias`.
- Forward calls `Structure.matmul(input, weight)` and adds the bias reshaped to broadcast along the last axis when enabled.

### Linkage

- **Requires:** [[Schemes]], [[Store]], [[Kit]], [[Structure]], [[Arith]], [[Tape]], [[Create]], [[Error]].
- **Consumed by:** [[Attention]] (projections and feed-forward), [[Recurrent]] (gate arithmetic), tests.

## Algorithm

1. Validate positive dimensions and the dtype is floating.
2. Draw `[inputs, outputs]` with `FanInUniform`; draw bias zeros `[outputs]` when enabled.
3. Insert `weight` and optional `bias` into a fresh store.
4. The step reads bound variables by `pass.prefix + "weight"` and `pass.prefix + "bias"`, records the matrix product, and adds the bias when enabled.

## Negative Logic (Prohibited Paths)

- Do NOT transpose the weight at call time; the weight layout is input-major `[inputs, outputs]`.
- Do NOT fold the bias into the weight matrix implicitly; the bias parameter stays separate.
- Do NOT let a non-positive dimension reach allocation.

## Edge Cases

- An input whose last axis differs from `inputs` fails with `ShapeMismatch` from the matrix product.
- A rank-one input yields a rank-one output of length `outputs`.
- Zero batch extents propagate through the product and addition.

## Depth

DEPTH SHALLOW. One parameter pair and one recorded product. Deletion test: callers would repeat bound-variable lookup and bias reshaping.

## Grill Log

- **Q:** Why input-major weight layout? **A:** It matches `matmul(input, weight)` directly. _Rationale:_ no transpose op is needed in the forward path. _Rejected:_ output-major weights requiring a transpose. **RESOLVED**

## Variants

- Rejected: a separate bias-free and biased module type; a flag keeps one parameter layout rule.

## Referenced by

[[Attention]] · [[Recurrent]] · [[Kit.NnTest]]
