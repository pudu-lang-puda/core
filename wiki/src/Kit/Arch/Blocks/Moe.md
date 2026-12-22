---
type: module
path: "@root/src/Kit/Arch/Blocks/Moe.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, moe, routing, load-balancing]
---

# Moe (Arch)

> `@Kit.Arch.Blocks.Moe`: Fine-grained Mixture-of-Experts (MoE) with always-active shared experts and auxiliary-loss-free dynamic bias load balancing.

## Governance

- `updateBalanceBias` answers a `Result`. Load and bias arrays of different lengths are refused with `ShapeMismatch`, naming both lengths. Two empty arrays return an empty array.

## Grill Log
- **Q:** Why use dynamic routing biases instead of an auxiliary load-balancing loss?
  **A:** Routing selects top-`k` experts using `gateScore + expertBias` while weighting expert outputs with pure normalized `gateScore`; after each step, `updateBalanceBias` decreases bias for overloaded experts and increases bias for underloaded experts by `gamma`, achieving balanced utilization without distorting the primary language modeling gradient. _Rationale:_ auxiliary-loss-free load balancing preserves model quality while preventing expert collapse. _Rejected:_ adding an auxiliary penalty term to the cross-entropy loss. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]]
