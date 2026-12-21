---
type: module
unit: arch
tier: Language
module: Kit.Arch.Language.RuntimeForward
tags: [module, arch, language, compute, runtime]
---

# Kit.Arch.Language.RuntimeForward

Hardware-independent Transformer forward execution dispatched through `Kit.Compute.Dispatch.Runtime` with per-operator dispatch telemetry.

## Contract

- Depends only on `Kit.Compute.Dispatch.Runtime` (Layer 2), never on a concrete backend unit.
- `uploadStoreToDevice` moves model parameters onto the target device once.
- `forwardHiddenWithRuntime` and `forwardLastLogitsWithRuntime` dispatch normalization, linear projections, SwiGLU, residual additions, and output projection through `Runtime`, returning both the model output and a `DispatchReport`.

## Grill Log

- **Q:** Why place runtime-dispatched Transformer execution in a dedicated module instead of appending to `Transformer.pudu`?
  **A:** Resolved — `Transformer.pudu` is 433 lines; splitting keeps both modules well below the 500-line ceiling and isolates compute-runtime integration from the CPU reference path.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Arch/Language/Transformer]]
- [[src/Kit/Compute/Dispatch/Runtime]]
