---
type: module
path: "website/src/Site/Facts/Units.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, facts]
aliases: [Units, units.toml reader]
---

# Units

## Purpose

The package's layers and units, read from `units.toml`, the manifest the dependency gate checks. The site lists nothing the gate does not know.

Depends on the standard library's TOML reader. [[website/src/Site/Publish/Contents]], [[website/src/Site/Publish/Declarations]], [[website/src/Site/View/Reference]], [[website/src/Site/View/Unit]], and [[website/programs/Publish]] use it.

## Exports

- `type Unit = { name, prefix, layer, summary, platform, requires, tiers }`: one active unit. `platform` is the platform names joined by `, `.
- `type Layer = { rank, name, units }`: a rank of the dependency order and the units that sit on it.
- `parse(source: Str) -> Result[Array[Layer], Str]`: the layers of a manifest, lowest first.
- `all(layers: &Array[Layer]) -> Array[Unit]`: every unit in layer order.
- `href(unit: &Unit) -> Str`: the overview address, `api/<name>/index.html`.
- `folder(unit: &Unit) -> Str`: the folder of a unit's reference pages, `api/<name>`.

## Behaviour

- Only units with `status = "active"` are read. A planned unit has no source to document, so it is not listed.
- The layers come from the `layer` tables of the manifest, in the order they are written. Each holds the active units whose `layer` equals its `rank`.
- `parse` refuses a file that does not parse, a file that declares no layers, and an active unit whose `layer` no declared rank matches. The error names the unit. A missing `layer` key reads as `-1`, which no rank has, so such a unit is refused too.

## Invariants

- A unit's pages live in one folder, `api/<name>`.

## Grill Log

- **Q:** Why read the manifest instead of keeping a list in the site?
  **A:** The dependency gate reads the same file, so the site cannot list a unit the gate does not know. _Rationale:_ one source for both. _Rejected:_ a second list in the site's code. **Status:** RESOLVED

- **Q:** Why keep planned units out?
  **A:** A planned unit has no source to document. _Rationale:_ a page with no declarations would be empty. _Rejected:_ listing planned units as placeholders. **Status:** RESOLVED

- **Q:** Why does the site fail on a manifest that does not parse?
  **A:** A site built from a misread manifest would publish wrong facts. _Rationale:_ the publisher stops on the first error and says which file. _Rejected:_ an empty layer list. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Unit]]
- [[website/test/Site/CatalogTest]]
