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
- `Transformer`, `createTransformer`, `transformerForward`, `transformerParams`
- `RnnNonlinearity`, `RNNBase`, `RNN`, `createRnn`, `rnnForward`

## Grill Log

- **Q**: Why place `TransformerModules` in the `Recurrent` tier?
  **A**: The `Kit.Nn` tier order in `units.toml` places `Recurrent` above both `Layers` and `Attention`, allowing `TransformerModules` to compose `Attention.create`, `Attention.block`, `Linear`, `Norm`, `Activation`, and `RnnSurface` in one module without violating tier boundaries. **RESOLVED**
- **Q**: How does `TransformerDecoderLayer` handle cross-attention between `tgt [B, T_tgt, D]` and `memory [B, T_src, D]`?
  **A**: It runs a pre-norm self-attention residual on `tgt`, then projects normalized `tgt` as queries and `memory` as keys and values through child `Linear` modules, computes scaled multi-head dot-product attention with recorded tape operations, adds the projected residual, and finishes with a pre-norm feed-forward residual. **RESOLVED**
- **Q**: How does `RNN` dispatch between `RnnTanh` and `RnnRelu` without a per-call match chain?
  **A**: It looks up `RnnNonlinearity` in the module-level `const` table `RNN_IS_RELU: Map[RnnNonlinearity, Bool]` and delegates each layer's sequence rollout to `RnnSurface.rnnRelu` or `RnnSurface.rnnTanh`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
