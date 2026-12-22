---
type: module
unit: nn
tier: Recurrent
source: src/Kit/Nn/Recurrent/TransformerModules.pudu
---

# `Kit.Nn.Recurrent.TransformerModules`

High-level multi-head attention, transformer encoder/decoder stacks, and stacked Elman RNN module wrappers built over `Kit.Nn.Attention.Attention`, `Kit.Nn.Layers`, and `Kit.Nn.Recurrent.RnnSurface`.

## Exports

- `MultiheadAttention`, `createMultiheadAttention`, `multiheadAttentionForward`
- `TransformerEncoderLayer`, `createTransformerEncoderLayer`, `transformerEncoderLayerForward`
- `TransformerEncoder`, `createTransformerEncoder`, `transformerEncoderForward`
- `TransformerDecoderLayer`, `createTransformerDecoderLayer`, `transformerDecoderLayerForward`, `decoderLayerParams`
- `TransformerDecoder`, `createTransformerDecoder`, `transformerDecoderForward`, `decoderParams`
- `Transformer`, `createTransformer`, `transformerForward`, `transformerForwardMasked`, `transformerParams`
- `RnnNonlinearity`, `RNNBase`, `RNN`, `createRnn`, `rnnForward`

## Masking

- Every decoder layer's self-attention uses kind `Causal` from [[Masks]], so a target step reads only the target steps at or before its own position.
- Encoder self-attention reads the source padding from the pass visibility, and the decoder's cross-attention reads the memory steps that the source padding holds.
- `transformerForwardMasked` takes `seenSource` and `seenTarget`, each a bool `[batch, time]` mask of the steps that exist. The source mask governs the encoder and the cross-attention. The target mask governs the decoder's self-attention.
- `transformerForward` is `transformerForwardMasked` with no padding on either side.
- The pass that leaves `transformerForwardMasked` carries the visibility it arrived with, so the caller's pass is unchanged.

## Grill Log

- **Q**: Why place `TransformerModules` in the `Recurrent` tier?
  **A**: The `Kit.Nn` tier order in `units.toml` places `Recurrent` above both `Layers` and `Attention`, allowing `TransformerModules` to compose `Attention.create`, `Attention.block`, `Linear`, `Norm`, `Activation`, and `RnnSurface` in one module without violating tier boundaries. **RESOLVED**
- **Q**: How does `TransformerDecoderLayer` handle cross-attention between `tgt [B, T_tgt, D]` and `memory [B, T_src, D]`?
  **A**: It runs a pre-norm self-attention residual on `tgt`, then projects normalized `tgt` as queries and `memory` as keys and values through child `Linear` modules, computes scaled multi-head dot-product attention with recorded tape operations, adds the projected residual, and finishes with a pre-norm feed-forward residual. **RESOLVED**
- **Q**: How does `RNN` dispatch between `RnnTanh` and `RnnRelu` without a per-call match chain?
  **A**: It looks up `RnnNonlinearity` in the module-level `const` table `RNN_IS_RELU: Map[RnnNonlinearity, Bool]` and delegates each layer's sequence rollout to `RnnSurface.rnnRelu` or `RnnSurface.rnnTanh`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[test/Kit/AttentionMaskTest]]
