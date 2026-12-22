---
type: test
path: "@root/test/Kit/PositionTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, arch, transformer, positions]
---

# PositionTest

> `@Test.Kit.PositionTest`: a family without rotary positions gets a learned position table, and a family whose positions cannot be modelled is refused.

## Principle

Gpt has no rotary positions, so the suite checks that its learned table `pos_embed.weight` gives a repeated token different logits at different positions. It checks that cached decoding matches the full pass within `1e-12`, so the table is read at absolute positions and the cache continues where the prefill stopped. It checks that a store without the table is refused. It checks that T5 is refused, because the shared forward pass has no relative position bias. Each case is a fact record checked by a `Rules` schema.

## Cases

| Unit | Function | Case | Expected |
| ---- | -------- | ---- | -------- |
| [[src/Kit/Arch/Language/Transformer]] | `forward` | A repeated token at two positions of a Gpt context. | The two logit rows differ. |
| [[src/Kit/Arch/Language/Transformer]] | `forwardHidden`, `forward` | A Gpt context decoded in cached steps, compared with the full pass. | Every logit matches within `1e-12`. |
| [[src/Kit/Arch/Language/Transformer]] | `forward` | A Gpt store with `pos_embed.weight` removed. | Refused. |
| [[src/Kit/Arch/Language/Transformer]] | `familySpec`, `initWeights` | The T5 family. | Refused with `UnsupportedOperation`. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Arch/Language/Transformer]]
