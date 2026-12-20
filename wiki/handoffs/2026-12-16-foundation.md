---
date: 2026-12-16
topic: foundation
from_role: Architect
to_role: Implementer
status: IN_PROGRESS
maturity: STABILIZING
tags: [handoff]
---

# Handoff: Foundation

Role transitions: Architect, then Implementer, then Forensic Guardian. The Forensic Guardian reviews the wiki parity of every change before it merges.

## Done

- Foundation units active: [[subsystems/Foundation]] (core, random, metrics), [[subsystems/Numerical primitives]] (tensor), [[subsystems/Execution abstractions]] (compute), [[subsystems/Hardware backends]] (compute-cpu), [[subsystems/Entry]] (entry).
- Dependency gate with folder tiers in place; findings DAG001 to DAG013 in [[architecture/LAYERS]].
- Internal fluent validation in place; see [[decisions/ADR-0004-internal-fluent-validation]].
- Governance vault created: [[00-INDEX]], [[grammar/pudu]], [[architecture/_MOC]].

## Decided (do not re-litigate)

- One package with internal units declared in `units.toml`: [[decisions/ADR-0001-single-package-internal-units]].
- Tensors are stored as packed binary64 lanes, narrower dtypes rounded on write with round-half-even: [[decisions/ADR-0002-binary64-lane-storage]].
- Folders are dependency tiers inside a unit: [[decisions/ADR-0003-folder-tiers]].
- Validators are built with schema and check, exported as validateX, enforced to `KitError`: [[decisions/ADR-0004-internal-fluent-validation]].
- The runtime refuses an operation no backend declares: [[decisions/ADR-0005-refuse-before-guess]].
- Metal is the next backend and is reserved as planned; the CPU backend is the only active adapter.

## Open / Remaining

Milestones, in dependency order. Each milestone adds a unit to `units.toml` as planned first and marks it active when its source exists.

1. Autograd: tape, backward engine, gradient checking. Layer 4.
2. Neural modules, optimizers, losses. Layer 5.
3. Tokenizers: byte-level BPE, WordPiece, Unigram. Layer 6.
4. Safetensors and model loading with bounded, validated headers. Layer 7.
5. Training loops. Layer 8.
6. Transformer architecture. Layer 9.
7. Metal backend. Layer 3, platform macos.
8. Inference and the key-value cache. Layer 10.
9. Quantization. Layer 10 or 11, decided when reached.
10. Fine-tuning. Layer 11.
11. Distributed computing. Layer 12.
12. Interoperability. Layer 13.
13. Applications. Layer 14.

Each milestone needs its mirrored module pages with Grill Logs before its implementation files exist.

## Exact next action

Author wiki/src/Kit/Autograd mirrored pages with Grill Logs, then implement the autograd unit (tape, backward engine, gradcheck) and mark it active in units.toml.

## Links

[[00-INDEX]] · [[architecture/LAYERS]] · [[architecture/QUALITY]] · [[grammar/pudu]] · [[CHANGELOG]] · [[decisions/_MOC]]

## Referenced by

- [[00-INDEX]]
- [[CHANGELOG]]
