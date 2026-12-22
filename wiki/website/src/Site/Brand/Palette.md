---
type: module
path: "website/src/Site/Brand/Palette.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, brand]
aliases: [Palette, Brand colours]
---

# Palette

## Purpose

The brand colours used by the generated artwork. Every colour in the P mark, the lockups, and the icon is taken from this module. [[website/src/Site/Brand/Mark]] reads them.

## Exports

| Constant | Value | Use |
| --- | --- | --- |
| `TILE_TOP` | `#151A21` | Top edge of the icon's tile. |
| `TILE_BOTTOM` | `#0B0E12` | Bottom edge of the icon's tile. |
| `GRID` | `#1C232C` | Grid lines on the icon's tile. |
| `BOWL_LIGHT` | `#5BC266` | Start of the bowl gradient. |
| `BOWL_DARK` | `#3E9E4A` | End of the bowl gradient. |
| `LANE` | `#DCF98C` | The three stem lanes on a dark ground, and the mark. |
| `LANE_ON_LIGHT` | `#B5DF6C` | The stem lanes on a light ground. |
| `WORDS_ON_DARK` | `#FFFFFF` | The words of the lockup on a dark ground. |
| `LINE_ON_DARK` | `#C9D3DC` | The rule beneath the words on a dark ground. |
| `WORDS_ON_LIGHT` | `#151A21` | The words of the lockup on a light ground. |
| `LINE_ON_LIGHT` | `#47525E` | The rule beneath the words on a light ground. |

## Invariants

- The generated SVG takes every brand colour from this module. No other module writes a brand hex value for artwork.
- The masthead colour `#262626` is in [[website/src/Site/Constants]] as `THEME_COLOR`, not here. It is the colour of the page chrome, not of the artwork.

## Grill Log

- **Q:** Why keep the brand colours in one module?
  **A:** The mark, the lockups, and the icon must show the same green. _Rationale:_ one constant per colour keeps the files equal. _Rejected:_ a colour written in each drawing. **Status:** RESOLVED

- **Q:** Why do the words and rule colours sit here and not in the drawing?
  **A:** Every brand colour is in one module, so a palette change is one edit. _Rationale:_ the drawing reads four values through its ground table. _Rejected:_ the four values written in the drawing module. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Lockup]]
- [[website/src/Site/Brand/Mark]]
- [[website/src/Site/Constants]]
