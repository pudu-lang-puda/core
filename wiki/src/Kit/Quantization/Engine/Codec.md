---
type: module
path: "@root/src/Kit/Quantization/Engine/Codec.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, quantization, codec]
---

# Codec (Quantization)

> `@Kit.Quantization.Engine.Codec`: const-table dispatched quantizers, dequantizers, double quantization, and quantized matmul.

## Grill Log
- **Q:** How does `QuantKind` dispatch quantize and dequantize?
  **A:** Const factory tables `QUANTIZERS` and `DEQUANTIZERS` keyed by `QuantKind`. _Rationale:_ obeys Kind factory law. _Rejected:_ match ladder. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
