---
type: adr
status: accepted
date: 2026-12-16
tags: [adr]
aliases: [ADR-0003, Folder Tiers]
---

# ADR-0003: Folder tiers

## Context

Inside one unit, modules are grouped into folders. Without a rule, a folder can import any sibling and the unit becomes a tangle that is hard to split later.

## Decision

Folders are dependency tiers. A unit lists its folders in `tiers`, lowest first. The core unit's tiers, lowest first, are Functions, Constants, Errors, Validation, Types, Platform, Numeric; Functions holds only shared function type aliases and sits beneath every other tier. A module imports modules of its own tier or of a tier beneath it. A module directly under the unit prefix is the facade and may import every tier. The gate enforces this: an import across tiers in the wrong direction is DAG012, and a folder missing from the list is DAG013.

## Consequences

- The tier order is a declared fact in `units.toml`, reviewed like any other manifest change.
- A shared piece used by a higher tier moves down a tier rather than being imported sideways.
- Folder names are part of the design. Renaming a folder changes a tier and requires a manifest change.
- Every folder created under a unit must be listed in the same change that creates it.

## Alternatives considered

- Folders as documentation only. Rejected: the gate could not check them.
- Flat unit folders. Rejected: units grow past the source-file limit and lose their internal shape.

## Referenced by

- [[decisions/_MOC]]
- [[architecture/LANGUAGE]]
- [[architecture/LAYERS]]
- [[subsystems/Dependency gate]]
- [[grammar/pudu]]
