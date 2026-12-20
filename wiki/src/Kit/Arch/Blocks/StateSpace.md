---
type: module
path: "@root/src/Kit/Arch/Blocks/StateSpace.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, ssm, ssd, delta-net, linear-attention]
---

# StateSpace (Arch)

> `@Kit.Arch.Blocks.StateSpace`: Linear-time sub-quadratic sequence blocks — State Space Duality (`ssdForward`) and Gated DeltaNet (`gatedDeltaNetForward`) with constant-size recurrent state.

## Grill Log
- **Q:** How does Gated DeltaNet improve associative recall over vanilla linear attention?
  **A:** Applies a decay gate `alpha_t` and targeted delta-rule erase-and-write update `S_t = alpha_t * S_{t-1} + beta_t * (v_t - alpha_t * S_{t-1} k_t) k_t^T`, overwriting stale values associated with `k_t` instead of accumulating colliding outer products. _Rationale:_ exact key-value memory editing in `O(T)` time and `O(d^2)` constant memory. _Rejected:_ additive-only linear attention without delta correction. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]]
