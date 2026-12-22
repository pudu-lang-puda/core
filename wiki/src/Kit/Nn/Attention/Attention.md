---
type: module
path: "@root/src/Kit/Nn/Attention/Attention.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, attention, transformer]
aliases: [Attention, Kit.Nn.Attention.Attention]
---

# Attention

> `@Kit.Nn.Attention.Attention`: multi-head self-attention and a pre-norm transformer block.

## Purpose

Builds multi-head self-attention over `[batch, time, embed]` inputs from recorded projection, reshape, permutation, product, softmax, dropout, and output projection steps. The transformer block composes two pre-norm residual stages through [[Compose]]: attention followed by a feed-forward network with a GELU activation.

## Interface

### Signatures

```pudu
export fn create(stream: &Stream, name: Str, embed: Int, heads: Int, dropout: Float64, useBias: Bool, dtype: DType) -> Drawn[Module]
export fn createMasked(stream: &Stream, name: Str, embed: Int, heads: Int, dropout: Float64, useBias: Bool, dtype: DType, kind: MaskKind) -> Drawn[Module]
export fn block(stream: &Stream, name: Str, embed: Int, heads: Int, hidden: Int, dropout: Float64, useBias: Bool, dtype: DType) -> Drawn[Module]
```

### Governance

- `embed`, `heads`, and `hidden` must be positive; `embed` must be divisible by `heads`; `dropout` must lie in `[0, 1)`; dtype must be floating (`InvalidArgument` otherwise).
- `create` is `createMasked` with kind `Everything`. `createMasked` takes a `MaskKind` from [[Masks]], which says which steps a query may read by position. With kind `Causal`, a step reads only the steps at or before its own position.
- Forward reads the padding from `pass.visible`, a bool `[batch, time]` mask carried by the pass. A step whose key is absent is not read, and a query with no visible key reads zero. Padding that is `None` means every step exists.
- `create` builds four linear projections named `query`, `key`, `value`, and `output`; their parameter stores are merged under those child names. Each projection uses `embed` inputs and outputs, except feed-forward layers which map `embed -> hidden -> embed`.
- Forward requires input rank three with last extent `embed` (`ShapeMismatch` otherwise) and produces `[batch, time, embed]`.
- Head dimension is `embed / heads`; scores are scaled by `1 / sqrt(headDimension)`.
- Attention dropout applies to the softmax probabilities only when the pass is in training, after softmax and before the product with values, so a dropped weight is exactly zero. The feed-forward block uses the pass through [[Compose]] and [[Activation]].
- The block is two residual pre-norm stages: `x + attention(norm1(x))` then `x + feedForward(norm2(x))` with layer norm epsilon `1e-5` and GELU between the two feed-forward linears.

### Linkage

- **Requires:** [[Linear]], [[Norm]], [[Activation]], [[Dropout]], [[Compose]], [[Kit]], [[Masks]], [[Structure]], [[Arith]], [[Composite functions]], [[Tape]], [[Tensor]], [[Error]].
- **Consumed by:** transformer models, tests.

## Algorithm

1. `create` constructs the four projection modules via `Linear.create`, threading the stream; merges their stores under child names; builds a step that captures the projections and head configuration.
2. Forward runs the three input projections, reshapes each to `[B, T, H, D]`, and permutes to `[B, H, T, D]`.
3. Delegates to `Masks.attend`, which records `scores = (queries @ transpose(keys)) * scale`, applies the kind and padding mask to the scores, runs softmax over the last axis, and runs `Dropout.apply` on the weights in training.
4. Records `context = probabilities @ values`; permutes back to `[B, T, H, D]`, reshapes to `[B, T, E]`, runs the output projection, and returns the pass with output.
5. `block` creates layer norms, attention, and two feed-forward linears with a GELU module, composes each stage with `Compose.residual` and `Compose.sequential`, and returns the sequential block module.

## Negative Logic (Prohibited Paths)

- Do NOT normalize scores with an unshifted exponential; `Composite functions` owns stabilized softmax.
- Do NOT omit the scale factor; unscaled dot products saturate softmax as head dimension grows.
- Do NOT leave a hidden key with weight. Hidden scores are replaced before softmax, and their weights are set to exact zero after it.
- Do NOT return rank-four context; reshape after the head merge.
- Do NOT let dropout run during evaluation; `Dropout.apply` checks the pass settings.

## Edge Cases

- A batch or sequence extent of zero yields empty projections and softmax over empty rows; callers normally avoid empty sequences.
- `heads == 1` degenerates to single-head attention; `heads == embed` gives head dimension one and scale one.
- Dropout rate zero leaves probabilities unchanged and consumes no random draws.
- The block requires a feed-forward hidden size distinct from the embed size is allowed; equal is ordinary.

## Depth

DEPTH DEEP. Multi-head reshaping, scaled scoring, dropout threading, output projection, and pre-norm block assembly live here. Deletion test: attention call sites would re-derive the head layout and softmax pipeline.

## Grill Log

- **Q:** Why self-attention only in this module? **A:** Cross-attention and caching belong to later inference and architecture units. _Rationale:_ keys and values from the same input cover the pre-norm transformer block the unit promises. _Rejected:_ a general query/key/value API with external keys before those units exist. **RESOLVED**
- **Q:** Why compose the block through `Compose` rather than writing one closure? **A:** Residual semantics and prefixed store merging already exist and stay consistent. _Rationale:_ one prefix rule and one residual rule across custom and built-in models. _Rejected:_ a bespoke block step duplicating residual addition. **RESOLVED**
- **Q:** Why is dropout applied after softmax rather than to the scores? **A:** A dropped weight must be exactly zero. Masking a score to zero only sets it to an ordinary score, which softmax still gives weight. _Rationale:_ dropping the probabilities makes a dropped weight zero in the context. _Rejected:_ dropout on scores before softmax. **RESOLVED**

## Variants

- Rejected: fused attention kernels; recorded operations keep gradients composed and testable in this unit.

## Referenced by

[[Kit.NnTest]] · [[test/Kit/TrainingSemanticsTest]] · [[test/Kit/AttentionMaskTest]] · [[Masks]]
