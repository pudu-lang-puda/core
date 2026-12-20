---
type: module
path: "@root/src/Kit/Quantization/Schemas/Config.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, quantization, schemas]
---

# Config (Schemas)

> `@Kit.Quantization.Schemas.Config`: dedicated validation schema for `QuantConfig`.

## Grill Log
- **Q:** Which `groupSize` values are accepted?
  **A:** Power-of-two block sizes in `{16, 32, 64, 128, 256}`. _Rationale:_ aligns with hardware vector and warp/SIMD group widths. _Rejected:_ arbitrary non-aligned group sizes. **RESOLVED**

## Referenced by
[[src/Kit/Quantization/Engine/Codec]]
