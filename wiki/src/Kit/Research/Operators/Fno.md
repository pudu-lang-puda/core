---
type: module
path: "@root/src/Kit/Research/Operators/Fno.pudu"
fidelity: Active
subsystem: "[[Research]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, research, neural-operator, fno, fft]
---

# Fno (Research)

> `@Kit.Research.Operators.Fno`: 1D Fourier Neural Operator (`fno1dLayer`) combining truncated spectral convolution via `Kit.Tensor.Ops.Signal` FFT/IFFT with a pointwise residual skip connection.

## Grill Log
- **Q:** Why truncate to the lowest `modes` Fourier frequencies in `fno1dLayer`?
  **A:** Low-frequency spectral filtering makes the operator resolution-invariant across discretizations while capping parameter count to `O(modes)` independent of grid length. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]]
