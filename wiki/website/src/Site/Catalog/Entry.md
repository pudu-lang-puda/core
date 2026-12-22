---
type: module
path: "website/src/Site/Catalog/Entry.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, catalog]
aliases: [Entry, Catalogue line]
---

# Entry

## Purpose

One catalogue line. The publisher writes each entry once, and the edge program and the search worker read it on every request.

Depends on [[website/src/Site/Catalog/Words]]. [[website/src/Site/Catalog/Store]], [[website/src/Site/Catalog/Filter]], and [[website/programs/Publish]] use it.

## Exports

- `type Entry = { kind, unit, name, owner, href, summary }`.
- `encode(entry: &Entry) -> Str`: the line, without its line break.
- `decode(line: Str) -> Option[Entry]`: the entry a line holds. A line without exactly seven fields holds none.
- `named(line: Str) -> Str`: the part of a line that holds the name and its words, with one space on either side.
- `text(line: Str) -> Str`: the first field, which is the text a search reads.
- `belongs(line: Str, kind: Str, unit: Str) -> Bool`: whether a line is of the kind and the unit asked for. Empty text restricts nothing.

## Line format

A line has seven tab-separated fields, in this order:

1. The searched text: a space, the lowered name, the name's words joined by spaces when the name has two or more, two spaces, then the lowered owner, summary, and unit, separated by spaces.
2. `kind`, 3. `unit`, 4. `name`, 5. `owner`, 6. `href`, 7. `summary`.

Behaviour:

- Tabs, carriage returns, and line feeds in any field become spaces, and the field is trimmed.
- A summary longer than 180 characters is cut at a word boundary and ends with `…`.
- `decode` reads fields 2 to 7 and ignores the searched text.
- The searched text does not include the kind or the address. A search does not match them.

## Invariants

- Every line has exactly seven fields. A breaking character cannot add a field or a line.
- An entry survives its line: `decode(encode(e))` gives back the same fields, except the summary when it was cut.
- `belongs` compares the kind field and the unit field, not the whole line. A declaration that shares a unit's name is not of that unit.

## Grill Log

- **Q:** Why store the lowered search text in the line?
  **A:** Lowering every line on every request would spend the CPU budget. _Rationale:_ the publisher lowers once. _Rejected:_ lowering at request time. **Status:** RESOLVED

- **Q:** Why is the searched text the first field?
  **A:** A search reads that field alone, and the first field needs no split of the rest of the line to find it. _Rationale:_ `text` takes the part before the first tab. _Rejected:_ the searched text as the last field. **Status:** RESOLVED

- **Q:** Why cut summaries at 180 characters?
  **A:** The catalogue is read on every search, so its size bounds the work. _Rationale:_ the page holds the full text. _Rejected:_ full summaries in the catalogue. **Status:** RESOLVED

- **Q:** Why does a break in a summary add no field?
  **A:** A break would end the line early. _Rationale:_ the summary's breaks become spaces before the line is written. _Rejected:_ escaping the breaks in the text. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Catalog/Store]]
- [[website/src/Site/Catalog/Words]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Suggest]]
- [[website/test/Site/CatalogTest]]
