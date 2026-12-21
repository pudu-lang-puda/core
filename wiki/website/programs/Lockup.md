---
type: program
path: "website/Lockup.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [program, website, brand]
aliases: [Lockup]
---

# Lockup

## Purpose

Writes the brand SVG files: the P mark for the site, the square icon for the root, and the lockup on a dark and on a light ground.

## Public surface

- Command `pudu run Lockup.pudu`, from the `website/` folder. [[website/build]] runs it first.
- Writes `template/public/mark.svg`, `template/public/lockup-dark.svg`, `template/public/lockup-light.svg`, and `icons/icon.svg`.
- Takes no arguments. It stops at the first file it cannot write, prints `Lockup.pudu: ` and the problem to the error stream, and exits with 1.

## Invariants

- Output comes only from [[website/src/Site/Brand/Mark]], which takes its colours from [[website/src/Site/Brand/Palette]]. The program holds no colour or path of its own beyond the four file names.
- The masthead uses `lockup-dark.svg`. The brand page of the docs links to `lockup-light.svg`.
- `icons/icon.svg` is overwritten by this program. The other icons in `icons/` are not written here.

## Grill Log

- **Q:** Why generate the logo files instead of committing them?
  **A:** The files come from the same source as the favicon and the header, so one generator keeps them equal. _Rationale:_ a committed file could drift from the palette. _Rejected:_ hand-edited SVG files. **Status:** RESOLVED

- **Q:** Why does the program not take a size argument?
  **A:** The mark's proportions are fixed by the brand rule. _Rationale:_ a size option would invite a scaled geometry. _Rejected:_ a size flag. **Status:** RESOLVED

- **Q:** Why is the icon written here and not committed?
  **A:** The icon is drawn from the same palette and mark as the lockup. _Rationale:_ one generator keeps the icon and the lockup equal. _Rejected:_ a committed icon file. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/build]]
- [[website/src/Site/Brand/Mark]]
- [[website/src/Site/Brand/Palette]]
