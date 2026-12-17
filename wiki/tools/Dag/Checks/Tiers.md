---
type: module
path: "@root/tools/Dag/Checks/Tiers.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, tool, dependency-gate, checks, tiers]
aliases: [Dag.Checks.Tiers, folder tiers]
---

# Dag.Checks.Tiers

> /** @Tools.Dag.Checks.Tiers — folder tiers inside one unit */

## Purpose

Enforces the folder order inside a unit. A unit lists its folders lowest first in `tiers`; a module may import modules of its own folder or of a folder beneath it. Modules placed directly under the unit prefix form the facade and sit above every tier. A module in a folder the unit does not list has no place in the order and is reported.

## Interface

### Signatures

```pudu
export fn tierOf(spec: &Spec, path: Str) -> Option[Int]
export fn placement(spec: &Spec, path: Str, origin: Str) -> Array[Finding]
export fn crossing(spec: &Spec, from: Str, target: Str, origin: Str) -> Array[Finding]
```

`tierOf` gives a module's rank: its index in the unit's tier list, the tier count for a facade module, or `None` when its folder is not listed. `placement` reports a module whose folder is not listed. `crossing` reports a same-unit import from a higher tier to a lower-ranked one.

### Governance

- Lower index means lower tier. A module may import its own tier or any tier with a smaller index.
- A facade module (the unit's root module, or a module with one segment below the prefix) has the highest rank and may import every tier.
- A same-unit import that climbs to a higher tier is a tier-violation finding, and the message names both tiers by folder name.
- Folder placement is checked for every module with source, before its imports.

### Linkage

- **Requires:** [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`) for `Finding`, `Spec`, and the finding constructor.
- **Consumed by:** [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`), which calls `placement` for each owned module and `crossing` for each same-unit import.

## Algorithm

1. `tierOf`: a module equal to the unit prefix is the facade. Otherwise drop the prefix and its dot, split the rest on dots; a path with fewer than two segments is the facade; otherwise the first segment is looked up in the tier list. Absent gives `None`.
2. `placement`: when `tierOf` is `None`, emit one unknown-tier finding naming the module and the unit.
3. `crossing`: compute both tiers. If either is unknown, report nothing. If the target's tier is at or below the importer's tier, report nothing. Otherwise emit one tier-violation finding naming both folders.
4. Folder names in messages come from the unit's list; the facade name is rendered as `facade`.

## Negative Logic (Prohibited Paths)

- Do not let a module in an unlisted folder pass silently; it must be reported as unknown-tier.
- Do not allow a lower-tier module to import a higher one, including across the facade boundary.
- Do not treat the facade as a tier inside the list; it sits above every listed tier by rank, not by name.
- Do not check tiers across units; cross-unit rules belong to layering and the import checks in the analysis.

## Edge Cases

- A unit with no `tiers` list: every module outside the facade has an unknown folder, so every nested module is reported. Units without tiers should keep their modules at the root or declare the tiers.
- A facade module may import any tier. A tier module importing the facade is reported as a tier violation, since the facade ranks above every tier.
- Two folders with the same name in one tier list resolve to the first index.
- A module one segment under the prefix is a facade even though it sits in no folder; this is the case the rule exists for.

## Depth

Shallow. Three functions, each a few lines of index arithmetic. The module is kept separate because the tier rule is a distinct concept with its own message shape, and because tests can state the rule without the whole analysis. Deletion test would move the index comparison into the analysis, which is a small cost.

## Grill Log

- **Q:** Why is the facade above every tier rather than at the bottom?
  **A:** The facade is the public surface that composes the internals; it must be free to import any tier and must never be imported as an internal by a tier. _Rationale:_ making it lowest would force internals to reach up to it for the public types. _Rejected:_ facade at tier zero (would forbid the composition the facade exists for).
- **Q:** Why report a module in an unlisted folder instead of placing it at the nearest tier?
  **A:** An unlisted folder has no agreed position, and guessing one would hide a missing decision. _Rationale:_ the remedy is to declare the folder at the rank its imports justify, which is the decision the developer must make. _Rejected:_ defaulting unlisted folders to the top tier (silently allows any import).
- **Q:** Should tier checks run across units?
  **A:** No. Units are ranked by layers; tiers are folder order inside one unit. _Rationale:_ a unit is the larger boundary and already has its own rule. _Rejected:_ a single global folder order (would couple unrelated units).

## Variants

- A tier table per layer instead of per unit: rejected, since folder order differs by unit and the manifest already carries it per unit.

## Referenced by

[[tools/Dag/Checks/Analysis]] · [[tools/DagTest]]
