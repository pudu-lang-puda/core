---
type: module
path: "@root/src/Kit/Nn/Attention/Masks.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, attention, masks, causal, padding]
aliases: [Masks, Kit.Nn.Attention.Masks]
---

# Masks

> `@Kit.Nn.Attention.Masks`: which keys each query may read, and scaled dot-product attention under that rule.

## Purpose

Decides what each query of an attention step may read. Two rules combine. A `MaskKind` relates the position of a query to the position of a key, and a padding mask names the keys that exist in each sequence. A key that is hidden by either rule receives a weight of exactly zero and draws no gradient. A query that sees no key at all reads zero, so left-padded causal batches stay defined. The module also holds the multi-head scaled dot-product attention that applies these masks, so that [[Attention]] and the decoder of [[TransformerModules]] share one definition of the rule.

## Interface

### Signatures

```pudu
export type MaskKind = | Everything | Causal
export type Heads = { count: Int, dropout: Float64, kind: MaskKind }

export fn visibility(kind: MaskKind, padding: &Option[Tensor], batch: Int, queries: Int, keys: Int) -> Fallible[Option[Tensor]]
export fn attend(pass: &Pass, heads: &Heads, queries: &Var, keys: &Var, values: &Var, padding: &Option[Tensor]) -> Passed[Var]
```

`MaskKind` derives `Show`, `Ord`, `Encode`, and `Decode`. `Heads` carries the head count, the dropout rate for weights, and the kind.

### Governance

- `Everything` lets every query read every key. `Causal` lets the query at position `q` read the keys at positions `k <= q`.
- `visibility` takes a padding mask of dtype bool and shape `[batch, keys]`, where `true` marks a key that exists. A padding mask that is not bool is refused with `InvalidArgument`, and one of another shape with `ShapeMismatch`. With no padding and kind `Everything`, `visibility` answers `None`. Otherwise it answers a bool mask of shape `[batch, 1, queries, keys]`, with a one wherever the key exists and the kind allows it.
- `attend` reads the query, key, and value sequences as `[batch, time, width]`. The width is divided into `count` heads, each of dimension `width / count`. Scores are scaled by `1 / sqrt(dimension)`.
- `attend` applies the mask to the scores before softmax. Hidden scores are replaced by a value below every visible score, and after softmax the weight of every hidden key is set to exactly zero.
- Dropout in `attend` acts on the weights after softmax, and only when the pass is in training.
- `attend` answers the merged context `[batch, queries, width]`, with the same shape as the query input.

### Linkage

- **Requires:** [[Composite functions]], [[Tape]], [[Arith]], [[Select]], [[Structure]], [[Error]], [[Callback]] (`BiMapper`), [[DType]], [[Shape]], [[Dropout]], [[Modules]] (`Module`), [[Tensor]].
- **Consumed by:** [[Attention]], [[TransformerModules]], and the test [[test/Kit/AttentionMaskTest]].

## Algorithm

1. `visibility` checks the padding dtype and shape. It returns `None` for kind `Everything` without padding.
2. Otherwise it walks rows, queries, and keys. A key is flagged when no padding is given or the padding marks it present, and the kind's entry in the constant table `PATTERNS` holds for the query and key positions.
3. `attend` splits queries, keys, and values into heads of shape `[B, H, T, D]`, transposes the keys, and records the product of queries and keys.
4. The product is scaled by `1 / sqrt(D)`.
5. `weigh` with no mask runs softmax over the last axis. With a mask, it records a constant hidden value of `lowest - 1000`, selects it where the mask is hidden, runs softmax, and then selects an exact zero where the mask is hidden.
6. `lowest` answers the smaller of zero and the smallest visible score.
7. Dropout is applied to the weights, then the weights are multiplied by the values, permuted back, and reshaped to `[B, T, E]`.

## Negative Logic (Prohibited Paths)

- Do NOT leave a hidden key with a weight after softmax. The selected weight is set to exact zero, so a dropped or hidden key contributes nothing.
- Do NOT accept a padding mask that is not bool. `visibility` refuses it.
- Do NOT key the kind rules by a match chain. Each kind's rule is an entry in the const `PATTERNS` table.
- Do NOT apply dropout to the scores. Dropout acts on the weights.

## Edge Cases

- A query with no visible key reads zero, because every weight it holds is zeroed. A left-padded causal batch therefore stays defined for its padded steps.
- Padding that marks every key present leaves the scores unchanged for kind `Everything`.
- Kind `Causal` without padding still produces a mask, since the rule alone hides later keys.
- The head count must divide the width. `Attention` checks this before any call reaches `attend`.

## Depth

DEPTH DEEP. The mask rule, the score replacement, the exact zeroing of hidden weights, and the multi-head product live here. Deletion test: the attention module and the transformer decoder would each rebuild the mask and the zeroing, and a causal decoder and a padded encoder could disagree on what a hidden key contributes.

## Grill Log

- **Q:** Why replace hidden scores before softmax and then zero their weights, rather than removing those keys? **A:** The softmax runs over the full score row with a fixed layout. A hidden score is set below every visible one, and its weight is then forced to zero. _Rationale:_ the code states that a hidden key gets a weight of exactly zero and no gradient, and that the replacement value is so far below the visible scores that its `exp` is zero in every dtype. **RESOLVED**
- **Q:** Why is dropout applied after softmax? **A:** A dropped score would still carry weight through softmax, so dropout acts on the weights. _Rationale:_ a dropped weight is exactly zero in the context. **RESOLVED**
- **Q:** What does a query that sees no key read? **A:** Zero. Every weight of that query is zero, so its context row is zero. _Rationale:_ the module doc states that this keeps left-padded causal batches defined. **RESOLVED**
- **Q:** Why is a padding mask refused unless it is bool? **A:** `visibility` checks the dtype first and refuses any other dtype with `InvalidArgument`, and checks the shape second. _Rationale:_ a numeric mask has no fixed meaning in this rule. **RESOLVED**

## Referenced by

[[Attention]] · [[TransformerModules]] · [[test/Kit/AttentionMaskTest]]
