---
type: module
path: "website/src/Site/Catalog/Filter.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, catalog, search]
aliases: [Filter, Explorer search, Search ranking]
---

# Filter

## Purpose

Reads a request from a query string, and answers it with one page of the catalogue: the matches, the total, and the words the answer was found by. This module does the same work for the explorer, the not-found page, and the search dialog.

Depends on [[website/src/Site/Catalog/Entry]], [[website/src/Site/Catalog/Kind]], [[website/src/Site/Catalog/Store]], [[website/src/Site/Catalog/Words]], and [[website/src/Site/Types]]. [[website/src/Site/View/Explorer]], [[website/src/Site/View/Suggest]], [[website/src/Site/View/Reference]], and [[website/programs/Edge]] use it.

## Exports

- `type Request = { words, kind, unit, page }`: empty text means no restriction.
- `type Found = Answered[Entry, Notes]`: `{ entries, total, page, pages, words, corrected }`. `Notes` holds `words` (the lowered words the answer was found by) and `corrected`.
- `PAGE_SIZE: Int = 40`.
- `request(written: Str) -> Request`: reads `q`, `kind`, `unit`, and `page` from the query string.
- `query(asked: &Request) -> Str`: the query string of a request. Unrestricted fields are left out.
- `search(store: &Store, asked: &Request) -> Found`: one page of matches.
- `nothing() -> Found`: an answer with no entries, on page 1 of 1.

## Request rules

- `q` is trimmed and cut at 80 characters.
- `kind` is kept only if [[website/src/Site/Catalog/Kind]] knows it. Otherwise it restricts nothing.
- `unit` is kept as trimmed text.
- `page` below 1, or not a number, is the first page.

## Search rules

1. **Restrict.** With a kind or a unit, only the lines that [[website/src/Site/Catalog/Entry]] `belongs` keeps are searched.
2. **Words.** The text is lowered and split on spaces. Empty words are dropped.
3. **Match.** A line matches when every word appears in the whole line, and every word appears in its searched text. The searched text holds the name, its words, the owner, the summary, and the unit. It does not hold the kind or the address.
4. **Rank.** Each word has a level against the name part of the line. The level is `EXACT` when the name is the words exactly. Otherwise a word that starts the name is 1, a whole word inside the name is 2, a word that starts a later word of the name is 3, a word inside a word of the name is 4, and a word outside the name (owner, summary, or unit) is 6. A line's key is the sum of its word levels, times 64, plus the name's length, capped at 63. Lower keys come first. The order of lines with equal keys is whatever the sort leaves, and the tests do not rely on it.
5. **Correct.** Only when no line matches the words as typed: each typed word is split into its parts with [[website/src/Site/Catalog/Words]], and each part is replaced by its nearest known word. The matches for the corrected words are the answer, and `corrected` is set when they differ from the typed words and there are matches.
6. **Page.** The matches are cut into pages of 40. A page past the end gives the last page. Only the lines of the answered page are decoded.

## Invariants

- `pages` is at least 1. `page` is between 1 and `pages`.
- The cost of a request is the scan of the catalogue plus the decoding of one page.
- A correction is never made when the typed words find something.

## Grill Log

- **Q:** Why do unit names match, and kinds not?
  **A:** The unit is part of the searched text, and the kind is chosen from the explorer's facets. _Rationale:_ a reader who types a unit name finds its entries, and the kind filter is the place for a kind. _Rejected:_ matching the kind name in the searched text. **Status:** RESOLVED

- **Q:** Why do exact names come first even when a unit name narrows the search?
  **A:** A reader who types a name expects that declaration first. _Rationale:_ the exact name takes the lowest key, so no word level can outrank it. _Rejected:_ ranking by the sum of levels alone. **Status:** RESOLVED

- **Q:** Why decode only the answered page?
  **A:** The cost of a request should not grow with the number of matches. _Rationale:_ the Worker has a 10 ms CPU budget. _Rejected:_ decoding every match and paging afterwards. **Status:** RESOLVED

- **Q:** Why is a misspelling corrected only when nothing matches?
  **A:** A correction above real results would push them down. _Rationale:_ the correction is a fallback, so a correct search never pays for it. _Rejected:_ a correction beside every query. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Edge]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Catalog/Store]]
- [[website/src/Site/Catalog/Words]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Suggest]]
- [[website/test/Site/CatalogTest]]
