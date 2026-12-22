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
- **Q:** How does the training graph rotate queries and keys so that gradients flow through the rotation?
  **A:** `record(tape, input, table, startPos)` applies the same rotation as `apply`, written in recorded operations for `[batch, heads, time, headDim]`: the input is split by slices into its first and second halves of the head width, each pair of halves is combined with the cosine and sine tables by products and sums, and the two rotated halves are joined back. Every step is a recorded operation on the tape, so the backward pass reaches the input. _Rationale:_ the rotation is linear with constant coefficients, and the existing slice, product, and join rules already give its exact gradient. _Rejected:_ a new operation kind for rotary embeddings, which would add a rule that duplicates the existing ones. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(config.theta > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(config.theta > 0.0)`. **RESOLVED**

## Referenced by
[[src/Kit/Arch/Language/Transformer]] · [[src/Kit/Arch/Language/Trainable]] · [[test/Kit/ArchTest]]
