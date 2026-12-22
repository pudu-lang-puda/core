---
type: module
path: "website/src/Site/View/Article.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, article]
aliases: [Article, Contents panel, On this page]
---

# Article

## Purpose

The article frame: the contents beside the text, the breadcrumb trail, the article body, the neighbours, and the list of sections. Guides, reference pages, unit overviews are framed here, and so are blog posts through [[website/src/Site/View/Blog]] and tutorials through [[website/src/Site/View/Learn]].

Depends on [[website/src/Site/Types]] and [[website/src/Site/View/Parts]]. [[website/src/Site/View/Blog]], [[website/src/Site/View/Layout]], and [[website/src/Site/Publish/Contents]] use it.

## Exports

- `type Entry = { title, path, entries }`: an entry of the contents. A group without an address only holds other entries.
- `type Section = { id, title, level }`: a heading of the page.
- `type Article = { path, heading, entries, trail, body, sections, editUrl, previous, next }`.
- `unwrapped(entries: Array[Entry]) -> Array[Entry]`: the entries without outer groups that hold one group and nothing else.
- `trail(steps: &Array[Link]) -> H.Node`: the breadcrumb, with the last step as the current page.
- `aside(sections: &Array[Section], editUrl: Str) -> H.Node`: the list of sections, and an edit link when one is known.
- `page(article: &Article) -> Html.Html`: the page inside its frame.

## Behaviour

- The contents open on the path to the current page. A group that leads to the page is open. Pages elsewhere are not expanded.
- The current page's link carries `aria-current="page"`.
- A labelled `Browse <book>` button sits above the trail. It opens the contents where the window is too narrow to show them beside the text.
- The contents have a filter: a field with a magnifying glass, a Clear button, and a status line that reads `N of M` or `No name matches`. It is written hidden, and [[website/assets]] shows it when the script runs. Entries that do not hold every typed word are hidden, groups open while the filter is in use and return to their former state when it is cleared, and the matching parts of the names are highlighted where the browser supports the highlight API. Escape empties the field.
- The aside is written only when the page has two or more sections. Below that the page is marked `is-plain`, and the layout has no aside.
- The edit link is written only for articles whose source is in `docs/`. It opens the source in the repository, and carries `rel="external noopener"`.
- Neighbours are written as Previous and Next links only where a neighbour exists.

## Invariants

- The trail ends with the page itself, and only the last step is not a link.
- Every link to another site carries `rel="external noopener"`, through [[website/src/Site/View/Parts]].

## Grill Log

- **Q:** Why does the contents open only where the reader is?
  **A:** A long list of every page would bury the current one. _Rationale:_ the reader sees their place and the path to it. _Rejected:_ every group open. **Status:** RESOLVED

- **Q:** Why are outer groups removed?
  **A:** A group that holds one group and no page adds a level and nothing else. _Rationale:_ the list starts at the first choice. _Rejected:_ keeping the empty level. **Status:** RESOLVED

- **Q:** Why is the aside left out on a page with one section?
  **A:** A single heading is not a list worth a panel. _Rationale:_ the layout marks the page plain, so its text takes the width. _Rejected:_ an aside with one entry. **Status:** RESOLVED

- **Q:** Why is the contents opened by a button on a narrow window?
  **A:** The contents would take the place of the text above the article. _Rationale:_ the reader opens the list when they want it. _Rejected:_ the contents above every article on a narrow window. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/assets]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Learn]]
- [[website/src/Site/View/Parts]]
- [[website/test/Site/PublishTest]]
