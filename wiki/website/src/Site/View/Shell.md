---
type: module
path: "website/src/Site/View/Shell.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, edge]
aliases: [Shell, Slot]
---

# Shell

## Purpose

The one place a published shell leaves for the edge host to fill. A shell is a published page that holds only the slot; the Worker cuts it at the slot and writes the answer there.

Depends on the standard library only. [[website/programs/Publish]] writes the slot, and [[website/edge]] looks for the same text.

## Exports

- `SLOT: Str = "<div data-edge=\"\"></div>"`: the slot text.
- `slot() -> Str`: the body of a shell page. It is the slot.
- `holds(html: &Str) -> Bool`: whether a page holds the slot exactly once.

## Invariants

- The slot text in `website/edge/worker.mjs` equals `SLOT`. [[website/test/Site/ViewTest]] reads the Worker's source and checks it.
- [[website/programs/Publish]] refuses to finish when a shell does not hold the slot exactly once.

## Grill Log

- **Q:** Why must the slot appear once?
  **A:** The Worker splits the shell at the slot and keeps both halves. _Rationale:_ two slots would split the page into three parts and corrupt the response. _Rejected:_ taking the first slot and ignoring the rest. **Status:** RESOLVED

- **Q:** Why is the slot text kept in one place?
  **A:** The Worker finds the slot by its text alone. _Rationale:_ the test reads both sources, so a change to one fails the build. _Rejected:_ two copies that must be kept equal by hand. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/edge]]
- [[website/programs/Publish]]
- [[website/test/Site/ViewTest]]
