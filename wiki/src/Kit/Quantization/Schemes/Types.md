---
type: module
path: "@root/src/Kit/Quantization/Schemes/Types.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, quantization, nf4, int8, affine]
---

# Types (Quantization)

> `@Kit.Quantization.Schemes.Types`: quantization kinds, NF4 normal-quantile codebook, config, and quantized tensor representation.

## Grill Log
- **Q:** Which quantization schemes are included in `QuantKind`?
  **A:** `Int8Symmetric`, `Affine4Bit`, and `Nf4` (16-level normal quantile codebook with optional double quantization). _Rationale:_ covers 8-bit, 4-bit affine, and QLoRA NF4 inference/training. _Rejected:_ single-scheme quantization. **RESOLVED**

## Referenced by
[[src/Kit/Quantization/Schemas/Config]] · [[src/Kit/Quantization/Engine/Codec]]
