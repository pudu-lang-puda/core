---
type: module
path: "@root/src/Kit/Arch/Blocks/Rope.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, rope, transformer]
---

# Rope

> `@Kit.Arch.Blocks.Rope`: Rotary Positional Embeddings with Default, Linear, Dynamic NTK, and YaRN frequency scaling.

## Grill Log
- **Q:** How does `RopeKind` dispatch inverse frequency computation?
  **A:** Const factory table `SCALERS` mapping `Default`, `Linear`, `Dynamic`, and `Yarn` to their frequency functions. _Rationale:_ obeys Kind factory law. _Rejected:_ match ladder. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(config.theta > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(config.theta > 0.0)`. **RESOLVED**

## Referenced by
[[src/Kit/Arch/Language/Transformer]] · [[test/Kit/ArchTest]]
