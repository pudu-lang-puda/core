---
type: module
path: "website/src/Site/Publish/Contents.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, publish]
aliases: [Contents publisher, Trails]
---

# Contents

## Purpose

The tables of contents of the published pages, and the trails and neighbours that lead to each page they list.

Depends on [[website/src/Site/Facts/Units]], [[website/src/Site/Types]], [[website/src/Site/View/Article]], and [[website/src/Site/View/Layout]]. [[website/src/Site/Publish/Documents]] and [[website/programs/Publish]] use it.

## Exports

- `HOME: Link`: `Home` at `/`. Every trail starts there.
- `GUIDES: Map[Str, Str]`: the guide folders and the names of their contents: `learn/` as Learn, `community/` as Community, and `foundation/` as Foundation.
- `folderOf(path: Str) -> Str`: the folder of a published path, with its closing slash, or empty for the root.
- `type Contents = { heading, above, items, entries }`: a table of contents, its heading link, the links above it, the book's items, and its entries as the article shows them.
- `shelves(books: &Array[Book], units: &Array[Unit]) -> Map[Str, Contents]`: every table of contents by the folder it governs.
- `neighbour(item: Option[Docgen.TocItem]) -> Option[Link]`: the link to a neighbour in reading order.
- `trailOf(contents: &Contents, page: &Docgen.Page) -> Array[Link]`: the trail to a page.

## Behaviour

- A book whose folder is a unit's folder (`api/<unit>/`) takes the unit's prefix as its title. Its trail above the heading is Home and then API reference.
- A book whose folder is one of `GUIDES` takes that name. Its trail above the heading is Home.
- A book in any other folder is not given a table of contents. Its pages are written without a shelf.
- Entries with an address get the clean address. A group without an address stays a group.
- The trail is the links above, then the heading, then the page itself. An index page of a folder ends at its heading.

## Invariants

- The order of the contents is the order of the book's items. The publisher does not sort pages.
- The module does not check that a page in the contents is published. The book's order and the generator's pages are trusted.

## Grill Log

- **Q:** Why take the order from the books and not sort the pages?
  **A:** The authors place pages in an order that reads well, and a sort would undo it. _Rationale:_ the generator's `toc.yml` already holds that order. _Rejected:_ alphabetical order. **Status:** RESOLVED

- **Q:** Why does a contents group without an address stay a group?
  **A:** A group is a heading with pages under it, and it has no page of its own. _Rationale:_ its entries are still reached through it. _Rejected:_ a link to an empty address. **Status:** RESOLVED

- **Q:** Why does a folder outside the guides and the units get no contents?
  **A:** Its pages have no shelf of their own, so no table of contents is drawn for them. _Rationale:_ the page is written wide, without a panel. _Rejected:_ an invented title for the folder. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Layout]]
