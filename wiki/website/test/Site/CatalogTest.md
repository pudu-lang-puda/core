---
type: test
path: "website/test/Site/CatalogTest.pudu"
fidelity: Active
tags: [test, website, catalog]
aliases: [CatalogTest, Catalog Tests]
---

# CatalogTest

## Purpose

Checks the catalogue: the kinds and their keys, the line of an entry, the search's filtering, ranking, correction, and paging, the catalogue text, and the units manifest. The fixtures are small, so each expected order can be read by hand.

Uses [[website/test/Site/Rules]] and checks [[website/src/Site/Catalog/Entry]], [[website/src/Site/Catalog/Filter]], [[website/src/Site/Catalog/Kind]], [[website/src/Site/Catalog/Store]], [[website/src/Site/Catalog/Words]], and [[website/src/Site/Facts/Units]].

## Cases

- **Kinds.** Every kind is found again by its key. Every kind has a key. An unknown key gives no kind.
- **Entries.** An entry survives its line. A break in a summary adds neither a field nor a line. The lowered name is held with its words. A line with too few fields holds no entry. A line is of its kind and unit, and a name is not a unit.
- **Searches.** The exact name comes first, then the start of a name, then a word in one. A kind leaves only its entries. A unit leaves only its own entries, and a declaration that shares a unit's name is not of that unit. A unit's name narrows the words beside it. Words typed apart find the name that joins them. An address is not searched. Words that match nothing find nothing. A page past the end is the last page. A request survives its query string. A bad page number is the first page, and words are kept as text.
- **Words and correction.** Names are split at punctuation and case changes. Slips are corrected, and short and unknown words are left alone. A misspelled search answers and says so. A search that finds something is never corrected. A qualified name finds its declaration.
- **Catalogue text.** Unit names keep their order. The most frequent word is first. There is one line for each entry and none after them. A text without both lines is refused.
- **Manifest.** Every layer is read. Only active units are listed. A unit's pages have one folder. A file that does not parse is refused, and so is an active unit on a layer that no table declares.

## Invariants

- Each case is a fact record with a `Rules` schema. A failing rule is named in the error stream.

## Grill Log

- **Q:** Why does the unit filter compare only the unit field?
  **A:** A declaration that shares a unit's name is a different thing. _Rationale:_ the `unit=optim` case has a function named `optim` in unit `tensor`, and it must not be listed. _Rejected:_ matching the unit name anywhere in the line. **Status:** RESOLVED

- **Q:** Why is the summary broken into a line of its own fields?
  **A:** A break in a summary would end the line early. _Rationale:_ the case checks that breaks add no field. _Rejected:_ escaping the breaks in the text. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Catalog/Store]]
- [[website/src/Site/Catalog/Words]]
- [[website/src/Site/Facts/Units]]
- [[website/test/Site/Rules]]
