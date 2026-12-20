---
type: module
path: "@root/src/Kit/Quantization/Engine/Microscale.pudu"
fidelity: Active
subsystem: "[[Quantization]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, quantization, fp8, mxfp4, hadamard, microscaling]
---

# Microscale (Quantization)

> `@Kit.Quantization.Engine.Microscale`: Blockwise FP8 (`E4M3` / `E5M2`), OCP Microscaling `MXFP4` (`E2M1` + shared `E8M0` power-of-two scale), and orthogonal Walsh-Hadamard outlier rotation.

## Grill Log
- **Q:** Why pair `MXFP4` (`E2M1` + `E8M0` block scales) with Walsh-Hadamard rotation (`hadamardRotate`)?
  **A:** Extreme activation or weight outliers widen the dynamic range of a 4-bit block and crush precision on inliers. An orthogonal normalized Walsh-Hadamard transform (`H H^T = I`, power-of-two width) spreads outlier energy uniformly across channels before `MXFP4` quantization without changing downstream dot products (`(x H)(w H)^T = x w^T`). _Rationale:_ micro-rotated 4-bit quantization preserves frontier LLM accuracy. _Rejected:_ per-tensor 4-bit quantization without microscaling or rotation. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]]
