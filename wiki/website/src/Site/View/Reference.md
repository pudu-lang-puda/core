---
type: module
path: "website/src/Site/View/Reference.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, reference]
aliases: [Reference index, API reference]
---

# Reference

## Purpose

The index of the API reference: every unit, grouped under the area it belongs to.

Depends on [[website/src/Site/Catalog/Filter]], [[website/src/Site/Facts/Units]], [[website/src/Site/View/Explorer]], and [[website/src/Site/View/Parts]]. [[website/programs/Publish]] draws the page.

## Exports

- `fragment(area: &Layer) -> Str`: the fragment an area is reached at: its name in lower case, with spaces written as hyphens.
- `page(areas: &Array[Layer]) -> Html`: the reference index.

## Behaviour

- A header with the title `API reference`, a lead about the package, and the explorer's search form. The page shows no ranks and no counts of units or areas.
- One section for each area that holds units, in the order of the manifest. Each section is headed by the area's name and lists its units as links to their overviews, each with its summary.

## Invariants

- Each unit's link is its overview at `api/<unit>/index.html`, given by [[website/src/Site/Facts/Units]].

## Grill Log

- **Q:** Why group units under areas?
  **A:** A reader finds a unit by the part of the package it serves. _Rationale:_ the areas are the groups that `units.toml` names. _Rejected:_ an alphabetical list. **Status:** RESOLVED

- **Q:** Why is the index drawn here and not taken from the generator's index?
  **A:** The generator's index does not group units by area, and the areas come from `units.toml`. _Rationale:_ one source for the area facts, the same one the dependency gate reads. _Rejected:_ a second grouping kept by the site. **Status:** RESOLVED

- **Q:** Why does the index show no ranks or counts?
  **A:** A reader chooses by name and area, and a count goes stale with each unit added. _Rationale:_ the labels a reader sees should not depend on the build's numbers. _Rejected:_ ranks and unit counts as labels. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
