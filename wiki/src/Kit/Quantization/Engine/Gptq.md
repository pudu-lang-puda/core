---
type: module
path: "@root/src/Kit/Quantization/Engine/Gptq.pudu"
fidelity: Active
subsystem: "[[Quantization]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, quantization, gptq, hessian]
---

# Gptq (Quantization)

> `@Kit.Quantization.Engine.Gptq`: Hessian-aware column-wise GPTQ weight quantization with damped inverse-Hessian error propagation.

## Grill Log
- **Q:** How does GPTQ improve over round-to-nearest (RTN) quantization?
  **A:** Computes the damped calibration Hessian `H = (2/N) X^T X + lambda * I`, inverts `H` via `Kit.Tensor.Ops.Decomp.inv`, quantizes each column `j` on a symmetric `bits`-bit grid, and compensates remaining columns `k > j` by subtracting `((w_j - q_j) / H^{-1}_{j,j}) * H^{-1}_{j,k}`, minimizing output activation squared error `||X W^T - X Q^T||_F^2`. _Rationale:_ second-order post-training quantization for frontier LLMs. _Rejected:_ naive independent RTN only. **RESOLVED**
- **Q:** Why does the column quantizer round with `roundEven`?
  **A:** Each column is quantized on a symmetric grid. A tie that rounds away from zero would move the codes of every column the same way, and the error compensation would carry that bias forward. `roundEven` sends a tie to the even code. _Rationale:_ the codes carry no systematic bias into the compensation. _Rejected:_ `round`. **RESOLVED**

## Referenced by
[[test/Kit/ModelInfraTest]] · [[test/Kit/StressTest]]
