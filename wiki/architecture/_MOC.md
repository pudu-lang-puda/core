---
type: moc
tags: [moc, architecture]
aliases: [Architecture]
---

# Architecture

The shape of the package: its vocabulary, its layer map, and the checks that keep both true.

| Page | Summary |
| --- | --- |
| [[architecture/LANGUAGE]] | The canonical vocabulary. Use these words exactly. |
| [[architecture/LAYERS]] | The sixteen layers, every unit with its status and tiers, and the dependency findings. |
| [[architecture/QUALITY]] | Validation, fact-record tests, mutation sanity, and the CI sequence. |

## Decisions shaping this area

- [[decisions/ADR-0001-single-package-internal-units]]
- [[decisions/ADR-0003-folder-tiers]]
- [[decisions/ADR-0004-internal-fluent-validation]]

## Subsystems

- [[subsystems/Dependency gate]]
- [[subsystems/Qualification]]

## Referenced by

- [[00-INDEX]]
- [[decisions/_MOC]]
- [[subsystems/_MOC]]
