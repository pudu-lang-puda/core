---
type: module
path: "website/src/Site/View/Unit.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, api]
aliases: [Unit overview, Tiers]
---

# Unit

## Purpose

The overview of one unit: what it is for, its area, the units it requires, and its modules by folder.

Depends on [[website/src/Site/Facts/Units]] and [[website/src/Site/View/Parts]]. [[website/src/Site/Publish/Declarations]] and [[website/programs/Publish]] use it.

## Exports

- `type Module = { name, tier, href, summary }`: a module of a unit, with the page it is read at, relative to the unit's folder.
- `tierOf(unit: &Unit, name: Str) -> Str`: the tier of a module. It is the folder that follows the unit's prefix, or empty when the module sits directly under the prefix.
- `page(unit: &Unit, area: Str, modules: &Array[Module]) -> Html`: the overview.

## Behaviour

- The overview opens with the kicker `Unit`, the unit's prefix as its title, and its summary.
- Facts: the area, the required units, each linked to its own overview, the number of modules, and the platform when `units.toml` names one.
- One section for each folder in the unit's tier order, headed by the folder's name with no position, with a table of its modules. A folder with no module shows nothing.
- A final section, `Entry modules`, lists the modules that sit above every tier.

## Invariants

- The tier of a module follows the folder order that `units.toml` gives in `tiers`. The overview lists tiers in that order.

## Grill Log

- **Q:** Why group modules by tier?
  **A:** Tiers are the folders that the dependency rules order. _Rationale:_ a reader sees the order a unit is built in. _Rejected:_ one flat table. **Status:** RESOLVED

- **Q:** Why link the requirements?
  **A:** A reader who wants a dependency should be one click from its overview. _Rationale:_ the requirements are units. _Rejected:_ plain names. **Status:** RESOLVED

- **Q:** Why is the platform shown only when one is named?
  **A:** Most units run everywhere, and an empty platform row would say nothing. _Rationale:_ the row appears only for a unit that `units.toml` restricts. _Rejected:_ a row that always shows. **Status:** RESOLVED

- **Q:** Why are the folders headed by name and not by position?
  **A:** The list is already in order, and a position in a heading goes stale when a folder is added. _Rationale:_ the heading names the folder a reader opens. _Rejected:_ `Tier i of n`. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
- [[website/test/Site/ViewTest]]
