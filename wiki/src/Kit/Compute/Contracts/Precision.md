---
type: module
unit: compute
tier: Contracts
module: Kit.Compute.Contracts.Precision
tags: [module, compute, precision]
---

# Kit.Compute.Contracts.Precision

Defines formal precision modes, execution path labels, and per-mode numerical contracts via constant factory tables.

## Contract

- `PrecisionMode`: `Fp64Reference | Fp32Standard | Fp16Accelerated | MixedPrecision`.
- `ExecutionPath`: `CpuLanes | AccelerateFp64 | MetalMpsFp32 | MetalMpsFp16 | MetalMslFp32 | ReferenceFallback`.
- `PrecisionContract`: declares input, compute, accumulator, and output dtypes alongside absolute and relative L2 tolerances.
- `contractOf(mode)` and `pathLabel(path)` dispatch through `const` factory tables without branching.

## Grill Log

- **Q:** Should `AccelerateFp64` and `MetalMpsFp32` share a precision contract?
  **A:** Resolved — No. `AccelerateFp64` computes in IEEE-754 binary64 (`Fp64Reference`), whereas `MetalMpsFp32` converts to float32 on device (`Fp32Standard`).

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Compute/Dispatch/Diagnostics]]
- [[src/Kit/Metal/Backend/Metal]]
