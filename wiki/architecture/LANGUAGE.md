---
type: glossary
tags: [architecture, glossary]
aliases: [Vocabulary, Language]
---

# Architecture vocabulary

These terms are used with one meaning across the code, the vault, and the handoffs. A reviewer rejects a change that uses a synonym where a canonical term exists.

## Unit

- **Definition:** A named, separately declared part of the package with its own module prefix, its own dependency list, and its own external list. Units are declared in `units.toml`.
- **Canonical name:** Unit (the manifest entry is `unit`).
- **Not:** Package, library, crate. The package is the whole of `@pudu-lang-puda/core`; a unit is a part of it.
- **Example:** The unit `tensor` with module prefix `Kit.Tensor`.

## Layer

- **Definition:** A rank from 0 to 15 that orders units by dependency. A unit may depend only on units of a strictly lower layer, with one exception recorded in [[architecture/LAYERS]].
- **Canonical name:** Layer.
- **Not:** Tier. A layer orders units; a tier orders folders inside one unit.

## Tier

- **Definition:** A folder inside one unit, given a rank within that unit. A module imports its own tier or a lower one. A module directly under the unit prefix is the facade and sits above every tier.
- **Canonical name:** Tier. Declared in the `tiers` array of a unit, lowest first.
- **Not:** Layer, module, folder by itself. A folder is a tier only when it is listed.

## Facade

- **Definition:** The module placed directly under a unit's prefix, which exposes the unit's public surface and may import every tier.
- **Canonical name:** Facade. Example: `Kit.pudu` is the facade of the entry unit.
- **Not:** Entry point, index.

## Seam

- **Definition:** A boundary where one unit's behaviour is supplied by a different implementation without the caller changing. A seam is a trait, a record of functions, or a validator handed across units.
- **Canonical name:** Seam. Registered in [[seams/_MOC]].
- **Not:** Interface in the general sense, and not a file boundary.

## Backend

- **Definition:** An implementation of the compute contract that runs operations on one device family.
- **Canonical name:** Backend. The CPU backend is active; the Metal backend is planned.
- **Not:** Driver, engine.

## Capability

- **Definition:** The self-report a backend gives: its name, device, availability, accepted data types, supported operation families, and vector width.
- **Canonical name:** Capability (the type `Capability`).
- **Not:** Feature flag. A capability is reported at runtime and read by dispatch.

## Fallback

- **Definition:** The policy dispatch follows when no backend on the tensor's device accepts an operation.
- **Canonical name:** Fallback. The only policy in the code is refusal.
- **Not:** Retry, retry-on-another-device. The package does not guess a substitute.

## Depth

- **Definition:** The amount of behaviour behind a small interface. A deep unit exposes few functions and hides much; a shallow one exposes as much as it hides.
- **Canonical name:** Depth, used as deep or shallow.
- **Not:** Nesting depth of folders. Folder depth is a tier.

## Finding

- **Definition:** One result of the dependency gate: a code `DAG001` to `DAG013`, a severity, and a remedy. See [[architecture/LAYERS]].
- **Canonical name:** Finding.
- **Not:** Error, warning, diagnostic. A finding is the gate's own word.

## Referenced by

- [[00-INDEX]]
- [[architecture/_MOC]]
- [[architecture/LAYERS]]
- [[architecture/QUALITY]]
- [[seams/Backend]]
- [[seams/Validation]]
- [[subsystems/Dependency gate]]
- [[decisions/ADR-0003-folder-tiers]]
