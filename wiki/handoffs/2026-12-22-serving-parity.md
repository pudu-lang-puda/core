---
date: 2026-12-22
topic: serving-parity
from_role: Architect
to_role: Implementer
status: BLOCKED
maturity: DRAFT
tags: [handoff]
---

# Handoff: Serving parity

Role transitions: Architect, then Implementer. The Forensic Guardian reviews the wiki parity of every change before it merges.

## Done

- Design recorded in [[src/Kit/Arch/Language/Trainable]], [[src/Kit/Arch/Blocks/Rope]], and [[src/Kit/Arch/Language/Transformer]].
- Suite written in [[test/Kit/ServingParityTest]].

## Blocked

- The source change in `src/Kit/Arch` is not written, so the suite does not compile yet.
- The implementer who prepared the design cannot supply the source. Another contributor must write it.

## Causes

- Training applies no rotary positions, while inference does.
- Tied embeddings train a separate head that the export drops.
- One fixed block design is built for every family.

## Exact next action

Write the source change described by the three design pages, then run `test/Kit/ServingParityTest.pudu`.

## Links

[[00-INDEX]] · [[src/Kit/Arch/Language/Trainable]] · [[src/Kit/Arch/Blocks/Rope]] · [[src/Kit/Arch/Language/Transformer]] · [[test/Kit/ServingParityTest]]

## Referenced by

- [[00-INDEX]]
