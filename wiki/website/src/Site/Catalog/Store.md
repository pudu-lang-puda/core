---
type: module
path: "website/src/Site/Catalog/Store.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, catalog]
aliases: [Store, Catalogue text]
---

# Store

## Purpose

The catalogue as one text, and as a value. The publisher writes it to `.build/catalogue.tsv`, and the edge program reads it on every request.

Depends on [[website/src/Site/Catalog/Entry]] and [[website/src/Site/Catalog/Words]]. [[website/src/Site/Catalog/Filter]] and [[website/programs/Publish]] use it.

## Exports

- `type Store = { units: Array[Str], vocabulary: Array[Str], lines: Array[Str] }`.
- `write(units: &Array[Str], entries: &Array[Entry]) -> Str`: the catalogue text.
- `read(text: &Str) -> Option[Store]`: the catalogue a text holds, or none when it has fewer than two lines.

## Format

1. The unit names, tab-separated.
2. The vocabulary, tab-separated: the distinct words of every entry name that are at least three characters long, the most frequent first.
3. One line for each entry, as [[website/src/Site/Catalog/Entry]] encodes it.

Lines are joined with line breaks, with none after the last line.

## Invariants

- The vocabulary is computed once, when the catalogue is written. A request never scans the names to find the known words.
- `read` takes the lines after the first two as entries. An empty line decodes to no entry.

## Grill Log

- **Q:** Why write the vocabulary at build time?
  **A:** A request must not scan every name to find the known words. _Rationale:_ the names do not change between builds, so the scan can run once. _Rejected:_ deriving the vocabulary per request. **Status:** RESOLVED

- **Q:** Why no closing line break?
  **A:** An empty last line would be read as an entry. _Rationale:_ the reader counts lines, so the end of the text must be exact. _Rejected:_ a trailing break for editors. **Status:** RESOLVED

- **Q:** Why is the catalogue one text and not one file per kind?
  **A:** The edge program reads one file, and a search is one scan. _Rationale:_ one read serves every kind, and the explorer's facets come from the same lines. _Rejected:_ a file per kind, which would need one read per kind. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Words]]
- [[website/test/Site/CatalogTest]]
