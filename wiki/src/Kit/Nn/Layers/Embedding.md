---
type: module
path: "@root/src/Kit/Nn/Layers/Embedding.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, layers, embedding]
aliases: [Embedding, Kit.Nn.Layers.Embedding]
---

# Embedding

> `@Kit.Nn.Layers.Embedding`: row lookup table for integer index tensors.

## Purpose

Maps a tensor of integer class indices to vectors of length `dimension`. The forward step validates every index is an exact integer within the table extent, gathers rows through recorded autograd gather (so repeated indices accumulate gradients), and reshapes the result to the index shape followed by `dimension`.

## Interface

### Signatures

```pudu
export fn create(stream: &Stream, name: Str, count: Int, dimension: Int, dtype: DType) -> Result[(Stream, Module), KitError]
```

### Governance

- `count` and `dimension` must be positive; dtype must be floating.
- Weight `[count, dimension]` is drawn with `StandardNormal`; local name is `weight`.
- Indices may have any rank; an index is valid when it is finite, integral, and in `[0, count)`. Invalid values fail with `OutOfBounds` or `InvalidArgument`.
- The output shape is the index tensor's shape with `dimension` appended.

### Linkage

- **Requires:** [[Schemes]], [[Store]], [[Kit]], [[Structure]], [[Tape]], [[Tensor]], [[Error]].
- **Consumed by:** sequence and language models, tests.

## Algorithm

1. Validate dimensions and dtype; draw the table with `StandardNormal`.
2. Forward reads the bound table variable and the input index tensor's flattened values.
3. For each value, check integrality and range, then append its integer index.
4. Record `Structure.gather(table, indices)` and reshape to `input.shape + [dimension]`.

## Negative Logic (Prohibited Paths)

- Do NOT truncate fractional indices silently; refuse them.
- Do NOT index the table with raw tensor ops; use recorded gather so gradients flow to the table.
- Do NOT use one-hot multiplication to gather rows; gather is cheaper and exact.

## Edge Cases

- An empty index tensor produces an empty output `[..., dimension]` with no gather rows.
- Negative indices are refused even though some frameworks wrap them.
- Input shape `[batch, sequence]` produces `[batch, sequence, dimension]`.

## Depth

DEPTH MODERATE. Index validation and shape restoration live here. Deletion test: every embedding call site would validate indices and reshape gathers itself.

## Grill Log

- **Q:** Why carry indices as floating tensors? **A:** All tensors share one lane storage. _Rationale:_ index tensors travel with the rest of the model data, and exact integral values are checked at the boundary. _Rejected:_ a second integer-tensor type. **RESOLVED**

## Variants

- Rejected: separate positional embedding handling; additive position encodings belong in the caller.

## Referenced by

[[Attention]] · [[Recurrent]] · [[Kit.NnTest]]
