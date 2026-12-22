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

## Algorithm

Every encoder and decoder works over whole lanes, so no value is visited on its own.

1. `quantize` checks that every element is finite when the lanes hold an undefined or endless value, then runs the encoder from `QUANTIZERS`.
2. `blocks` splits the lanes into runs of `groupSize`; the last run may be short. `spread` lays each block's scale, and its zero point for affine blocks, beside every value of that block. Filled blocks are built with one concatenation.
3. Int8 and Affine4Bit divide the offset values by the spread scale. `nearestCodes` takes the magnitude, adds one half and floors it, which rounds halves away from zero, then restores the sign and clamps to the code range.
4. NF4 divides by the block's largest magnitude and counts, for each value, how many codebook midpoints it passes. The codebook ascends, so that count is the index of the nearest level.
5. `dequantize` restores double-quantized scales when present, builds the value of each code from the codebook or from its scale and zero point, and checks that the codes and scales fill the shape. A mismatch is refused as `CorruptArtifact`.
6. `compressScales` stores the block scales as 8-bit codes around their mean, with one scale for the whole set.

## Linkage

- **Requires:** `Std.Lanes` (whole-lane kernels, selection, gather), `Std.Math.Float` (finiteness, absolute value, conversion), `Std.Option` (absent-case handling), [[src/Kit/Core/Errors/Error]], [[src/Kit/Core/Functions/Callback]], [[src/Kit/Core/Types/DType]], [[src/Kit/Core/Types/Shape]], [[src/Kit/Quantization/Schemas/Config]], [[src/Kit/Quantization/Schemes/Types]], [[src/Kit/Tensor/Ops/Linalg]], [[src/Kit/Tensor/Storage/Tensor]]

## Grill Log
- **Q:** How do negative values reach their nearest code?
  **A:** The magnitude is rounded, halves away from zero, and the sign is restored afterwards. Rounding a signed value directly would send a half toward positive infinity on one side and negative infinity on the other, which is not the nearest code of either sign. _Rationale:_ the same rule holds for both signs, so a value and its negation take mirrored codes. _Rejected:_ rounding the signed value with a floor, which takes a different code for -x than for x. **RESOLVED**

- **Q:** Why is a corrupt code or scale refused at decode?
  **A:** A code without a level or a block without a scale leaves fewer values than the shape holds, and the rest of the tensor would be read from the wrong block. `dequantize` counts the values it produced against the shape and refuses a mismatch as `CorruptArtifact`, naming the code and scale counts. _Rationale:_ a decoded tensor always has the shape it claims, and damage is reported rather than repaired. _Rejected:_ padding or truncating the values, which would hide the damage. **RESOLVED**

- **Q:** How does `QuantKind` dispatch quantize and dequantize?
  **A:** Const factory tables `QUANTIZERS` and `DEQUANTIZERS` keyed by `QuantKind`. _Rationale:_ obeys Kind factory law. _Rejected:_ match ladder. **RESOLVED**

- **Q:** Why does `quantize` refuse an element that is not finite?
  **A:** No code stands for an undefined or endless value, so the encoder would return an ordinary number in its place. Every element is checked before any encoder runs, and the refusal names the first value that is not finite. _Rationale:_ the quantized tensor then holds only values that a code can stand for. _Rejected:_ encoding such a value as a clamped code. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]]
[[test/Kit/QuantCodecTest]]
