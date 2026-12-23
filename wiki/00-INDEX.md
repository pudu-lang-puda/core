---
type: index
tags: [moc, index]
aliases: [Index, Front Door]
---

# Pudu AI Core: Index

The front door to the vault. Start here, then follow the Maps of Content (MOCs). The vault is the shareable source of truth for the `@pudu-lang-puda/core` package; the code and this vault change together.

## Maps of Content

| Map | Contents |
| --- | --- |
| [[src/_MOC]] | One page per shipped source file, mirroring `src/` depth for depth. |
| [[tools/_MOC]] | Pages for the dependency gate and its tooling. |
| [[test/_MOC]] | Pages for the test suites. |
| [[examples/_MOC]] | Pages for the runnable examples under `examples/`. |
| [[architecture/_MOC]] | Vocabulary, the layer map, and the quality gates. |
| [[domain/_MOC]] | Domain glossary: the concepts tensors are made of. |
| [[seams/_MOC]] | Seam registry: backend and validation boundaries. |
| [[subsystems/_MOC]] | Bounded contexts, one per layer group or gate. |
| [[decisions/_MOC]] | Architecture decision records. |
| [[website/_MOC]] | The public site under `website/`: brand, catalogue, views, programs, and the edge host. |

## Governance pages

| Page | Purpose |
| --- | --- |
| [[grammar/pudu]] | Pudu language laws observed in this repository. |
| [[CHANGELOG]] | Dated ledger of logic deltas. |
| [[handoffs/2026-12-16-foundation|Foundation handoff]] | The foundation continuity page and its exact next action. |
| [[handoffs/2026-12-21-website|Website handoff]] | The active continuity page for the website and its exact next action. |
| [[handoffs/2026-12-22-serving-parity|Serving parity handoff]] | The blocked serving-parity page: design done, source change not written, and its exact next action. |

## Reading order for a new contributor

1. [[architecture/LANGUAGE]] for the shared vocabulary.
2. [[grammar/pudu]] before writing any Pudu code.
3. [[architecture/LAYERS]] for where a unit may depend.
4. The active handoff, then the mirrored page of the file you intend to change.

## Referenced by

- [README](../README.md)
- [AGENTS](../AGENTS.md)
- [CONTRIBUTING](../CONTRIBUTING.md)
