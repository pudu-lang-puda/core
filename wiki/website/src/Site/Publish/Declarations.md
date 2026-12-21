---
type: module
path: "website/src/Site/Publish/Declarations.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, publish, api]
aliases: [Declarations publisher, Generator configuration]
---

# Declarations

## Purpose

Turns the units of `units.toml` into the generator's configuration and into the declarations the catalogue lists. It also draws the stub each unit overview is written from.

Depends on [[website/src/Site/Catalog/Entry]], [[website/src/Site/Facts/Units]], [[website/src/Site/View/Layout]], and [[website/src/Site/View/Unit]], and on the generator's API modules. [[website/programs/Publish]] uses it.

## Exports

- `type Documented = { unit, area, modules, references }`: a unit with its area's name, its generator modules, and its references by identifier.
- `configuration(settings: &Json, units: &Array[Unit]) -> Json`: the generator's settings with one `metadata` entry for each unit.
- `stub(unit: &Unit) -> Str`: the content file of a unit's overview, with its title and description. Its body is drawn when the site is built.
- `documented(layers: &Array[Layer], input: &Build.Input) -> Array[Documented]`: every unit's declarations, in the order of the configuration.
- `modulesOf(held: &Documented) -> Array[Overview.Module]`: the modules of a unit as its overview lists them.
- `entries(held: &Documented) -> Array[Entry]`: the catalogue entries of a unit.

## Behaviour

- Each unit gets one `metadata` source: `src` as `../src`, the files `<prefix path>.pudu` and, unless the unit has child units, `<prefix path>/**/*.pudu`. The destination is `api/<name>`, the namespaces are nested, and each declaration links to its line in the repository.
- A unit is an entry when another unit's prefix sits under its own. An entry takes only its own file, because its children have their own entries.
- Each module becomes a `module` entry with an empty owner. Each member becomes an entry of its own kind, with its module as owner. Each address is the generator's reference, cleaned, or the unit's overview when the generator has none.
- Summaries come from the generator's model.

## Invariants

- The units in the configuration and the units in `documented` come from one list, so a page cannot belong to a unit the manifest does not list.

## Grill Log

- **Q:** Why is the generator configuration built from the same unit list as the pages?
  **A:** Each generator entry and each documented unit come from one list. _Rationale:_ a page cannot belong to a unit that the manifest does not list. _Rejected:_ a second list for the configuration. **Status:** RESOLVED

- **Q:** Why does a unit with child units take only its own file?
  **A:** Its children have their own entries, so a second glob would document their declarations twice. _Rationale:_ each declaration appears under one unit. _Rejected:_ a glob over the whole prefix for every unit. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Unit]]
