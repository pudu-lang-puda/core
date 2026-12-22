---
type: module
path: "@root/src/Kit/Arch/Language/Bert.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, language, bert, deep]
aliases: [Bert, Kit.Arch.Language.Bert]
---

# Bert

> /** @Kit.Arch.Language.Bert — bidirectional BERT encoder with embeddings, post-norm attention/FFN layers, padding mask, pooler, and optional MLM head */

## Purpose

Executes full bidirectional BERT encoder inference over real pretrained weights (`word_embeddings`, `position_embeddings`, `token_type_embeddings`, `LayerNorm`, multi-head bidirectional self-attention with padding masks, exact GELU FFN, pooler, and optional masked-language-modeling head), exposing intermediate embeddings and per-layer hidden states for layerwise numerical qualification.

## Interface

### Signatures

```pudu
export type BertConfig = { vocabSize: Int, hiddenSize: Int, numLayers: Int, numHeads: Int, intermediateSize: Int, maxPositionEmbeddings: Int, typeVocabSize: Int, layerNormEps: Float64 }
export type BertOutput = { embeddings: Tensor, layerHiddenStates: Array[Tensor], finalHidden: Tensor, pooled: Option[Tensor], mlmLogits: Option[Tensor] }

export type BertEncoded = { inputIds: Array[Int], tokenTypeIds: Array[Int], attentionMask: Array[Int] }

export fn loadWordPieceVocab(path: Str) -> Result[Map[Str, Int], KitError]
export fn encodeSentencePair(vocab: &Map[Str, Int], textA: Str, textB: Str, padToLen: Int) -> Result[BertEncoded, KitError]
export fn forward(config: &BertConfig, weights: &Store, inputIds: &Array[Int], tokenTypeIds: &Array[Int], attentionMask: &Array[Int]) -> Result[BertOutput, KitError]
```

### Governance

- Validates `inputIds.length() > 0`, matching `tokenTypeIds` and `attentionMask` lengths, and `hiddenSize % numHeads == 0`.
- Padding mask positions (`attentionMask[j] == 0`) receive `-10000.0` additive bias before attention softmax so padding tokens do not leak into valid token representations.
- Uses exact Gaussian error-function GELU `0.5 * x * (1 + erf(x / sqrt(2)))`, where `erf` is the shared function of [[src/Kit/Core/Numeric/ErrorFunction]], and post-LayerNorm residual connections matching standard BERT checkpoints.
- Pooler (`pooler.dense`) and MLM head (`cls.predictions.*`) are executed when present in `weights` and omitted (`None`) when absent.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Option`, `Std.Order`, `Std.Show`, [[Error]], [[DType]], [[Store]], [[Elementwise]], [[Linalg]], [[Tensor]], [[src/Kit/Core/Numeric/ErrorFunction]]
- **Consumed by:** Pretrained model qualification tests and encoder pipelines

## Algorithm

1. Gather `word_embeddings[inputIds]`, `position_embeddings[0..seqLen]`, and `token_type_embeddings[tokenTypeIds]`, sum them, and apply `embeddings.LayerNorm`.
2. For each layer `l` in `0..numLayers`:
   - Project `Q`, `K`, `V` via `x @ W^T + b`, reshape into `[numHeads, seqLen, headDim]`.
   - Compute scaled dot-product attention `(Q @ K^T) / sqrt(headDim) + mask`, softmax over keys, multiply by `V`, concatenate heads.
   - Apply `attention.output.dense + b`, add residual, apply `attention.output.LayerNorm`.
   - Apply `intermediate.dense + b` + exact GELU, then `output.dense + b`, add residual, apply `output.LayerNorm`.
   - Record the layer hidden state in `layerHiddenStates`.
3. Optionally compute `pooled = tanh(finalHidden[0] @ pooler.weight^T + pooler.bias)` and `mlmLogits` when the corresponding weights exist in `weights`.

## Negative Logic (Prohibited Paths)

- Do NOT apply causal masking to bidirectional BERT self-attention.
- Do NOT require pooler or MLM weights when running a base-encoder-only checkpoint.

## Edge Cases

- Single-token sequence (`seqLen == 1`) executes without shape errors.
- Fully padded trailing tokens (`attentionMask = [1, 1, 0, 0]`) are masked out of all attention weights for valid positions.

## Depth

DEPTH status DEEP. Implements the exact pretrained BERT encoder math with full intermediate state observability.

## Grill Log

- **Q:** Why use exact `erf` GELU instead of the tanh approximation in BERT?
  **A:** Standard BERT checkpoints use exact `0.5 * x * (1 + erf(x / sqrt(2)))`; using the tanh approximation introduces ~1e-4 divergence per layer. **Status:** RESOLVED

- **Q:** Why does the exact GELU call the shared error function instead of a local approximation?
  **A:** The previous local approximation had an absolute error near `1.5e-7`, far above the `1e-12` accuracy of the shared module, so the encoder's activations drifted from a reference computed with exact `erf`. GELU now reads [[src/Kit/Core/Numeric/ErrorFunction]], which gives the package one error function. _Rejected:_ keeping a private approximation in the encoder. **RESOLVED**

- **Q:** Should weights be expected in `[out, in]` checkpoint layout or pre-transposed `[in, out]`?
  **A:** Accept canonical checkpoint `[out, in]` linear weight layout directly via `View.t` so pretrained checkpoint tensors load with minimal mutation and exact shape preservation. **Status:** RESOLVED

## Referenced by

[[Arch]]
