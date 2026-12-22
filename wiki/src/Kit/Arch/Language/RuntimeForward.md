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
- The device path implements rotary positions, root-mean-square normalization, and the gated sigmoid-linear (SwiGLU) feed-forward. A family that needs anything else is refused with `UnsupportedOperation` before any device work: shifted normalization weights (Gemma), a Gaussian gate, parallel residuals, or learned positions.
- A sliding-window family (Mistral) is refused once the context is longer than its window.
- The device path never falls back to host work, so a caller who chose it gets the device result or a refusal, never different logits.

## Grill Log

- **Q:** Why place runtime-dispatched Transformer execution in a dedicated module instead of appending to `Transformer.pudu`?
  **A:** Resolved — `Transformer.pudu` is 433 lines; splitting keeps both modules well below the 500-line ceiling and isolates compute-runtime integration from the CPU reference path.
- **Q:** Why refuse an unsupported family and not compute the missing step on the host?
  **A:** A caller who chose a device path must not get silent host work or different logits. _Rationale:_ a host step hides a cost and a result the caller did not choose. _Rejected:_ a host fallback for the missing step. **RESOLVED**

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Arch/Language/Transformer]]
- [[src/Kit/Compute/Dispatch/Runtime]]
- [[test/Kit/FamilyRulesTest]]
