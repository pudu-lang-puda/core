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

- **Q:** Why does `quantize` refuse an element that is not finite?
  **A:** No code stands for an undefined or endless value, so the encoder would return an ordinary number in its place. Every element is checked before any encoder runs, and the refusal names the first value that is not finite. _Rationale:_ the quantized tensor then holds only values that a code can stand for. _Rejected:_ encoding such a value as a clamped code. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
