---
type: module
path: "website/src/Site/Brand/Mark.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, brand, svg]
aliases: [Mark, Lockup drawing, Icon]
---

# Mark

## Purpose

Draws the P mark, the lockup that sets "PUDA Foundation" beside it, and the square icon as standalone SVG text. The lockup sets "PUDA" beside the mark and "Foundation" beneath it. The words are outlines, so the files show the same letters on a machine without the site's fonts.

Depends on [[website/src/Site/Brand/Palette]] and [[website/src/Site/Types]]. [[website/programs/Lockup]] writes its output.

## Exports

- `type Ground = OnDark | OnLight derives Show, Ord`: the background a lockup is placed on.
- `type Ink = { words, line, lanes }`: the colours a ground asks for.
- `mark() -> Str`: the mark alone, 393 by 414, on a transparent ground, with the accessible name `PUDA`.
- `lockup(ground: Ground) -> Str`: the mark with the words, 326 by 96, on a transparent ground. Its accessible name is `PUDA Foundation`.
- `icon() -> Str`: a 512 by 512 square with the brand's dark tile and its grid, and the mark centred on it. It is written to `icons/icon.svg`.

## Behaviour

- The inks are a `const` table keyed by `Ground`. `ink` reads that table. Nothing derives a ground's colours per call.
- The bowl is a path with a linear gradient from `BOWL_LIGHT` to `BOWL_DARK`. The stem is three lanes clipped to the stem shape.
- On `OnDark` the words are `WORDS_ON_DARK` and the rule is `LINE_ON_DARK`. On `OnLight` they are `WORDS_ON_LIGHT` and `LINE_ON_LIGHT`. The four values come from [[website/src/Site/Brand/Palette]].

## Invariants

- The mark is never altered: its size is fixed, and no function takes a size.
- The words and the rule are fixed outline paths, not text elements.
- The module reads no file. [[website/programs/Lockup]] writes its output.

## Grill Log

- **Q:** Why outline the words?
  **A:** The files show the same letters without any font. _Rationale:_ a text element would need the font to be installed. _Rejected:_ text elements in the SVG. **Status:** RESOLVED

- **Q:** Why are the sizes fixed?
  **A:** The mark's proportions are set by the brand rule. _Rationale:_ a size option would invite a scaled geometry. _Rejected:_ a size parameter. **Status:** RESOLVED

- **Q:** Why does the icon sit on a tile?
  **A:** The icon is shown on its own in browser tabs and results, so it carries its own ground. _Rationale:_ the tile is the brand's dark ground with its grid, drawn from the same palette as the mark. _Rejected:_ no tile. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Lockup]]
- [[website/src/Site/Brand/Palette]]
- [[website/src/Site/Types]]
