---
type: module
path: "website/src/Site/View/Parts.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view]
aliases: [Parts, View helpers]
---

# Parts

## Purpose

The small components every view is built from: text, boxes, links, buttons, prose with code runs, and the marked text of a search result.

Depends on [[website/src/Site/Types]] for the `Table` template, and on [[website/src/Site/Catalog/Kind]] for the letter and the label of a kind. Used by every view under [[website/src/Site/View/Explorer]], [[website/src/Site/View/Home]], [[website/src/Site/View/Reference]], [[website/src/Site/View/Suggest]], and [[website/src/Site/View/Unit]].

## Exports

- `type Weight = Solid | Outline | Dark derives Show, Ord`: how strongly a button asks to be pressed.
- `words(name: Str, className: Str, content: Str) -> Html`: an element that holds only text. An empty class is left out.
- `box(name: Str, className: Str, children: Array[Html]) -> Html`: an element with a class.
- `opening(title: Str, lead: Str) -> Html`: a heading with the paragraph that introduces its section.
- `link(href: Str, className: Str, label: Str) -> Html`: a link. An address starting with `https://` carries `rel="external noopener"`.
- `button(href: Str, weight: Weight, label: Str) -> Html`: a link drawn as a button.
- `prose(content: Str) -> Html`: text with its backquoted runs shown as code. Everything is escaped.
- `marked(content: Str, sought: &Array[Str]) -> Html`: the text with every occurrence of a lowered word marked in `mark`.
- `SEARCH_ICON: Str`: the magnifying glass that every search field shows.
- `tile(kind: Str) -> Html`: the letter tile of a kind, with the class `tile is-<key>`. It is hidden from assistive technology, because the words beside it say the same.
- `placed(kind: Str, owner: Str) -> Str`: what an entry is and where it is declared, as one phrase, such as `Function in Kit.Tensor`. With no owner, the kind's label alone.

## Behaviour

- `button` reads its class from a `const` table keyed by `Weight`.
- `tile` takes its letter from `Kind.named`. A key no kind has gets an empty letter.
- `marked` scans from left to right. At each position it finds the earliest occurrence of any word, and the longest one when several begin there. A text whose lowered form has a different length is shown unmarked, because its positions would not agree.

## Invariants

- Text from the catalogue or from a request is never written as markup.

## Grill Log

- **Q:** Why does `prose` escape everything first?
  **A:** Catalogue summaries and unit summaries are text, and some carry characters that would break markup. _Rationale:_ escaping is the only way to keep their content as text. _Rejected:_ trusting the source text. **Status:** RESOLVED

- **Q:** Why does an external link carry `noopener`?
  **A:** A link that leaves the site should not hand it the page. _Rationale:_ the default for a link out is safe. _Rejected:_ a plain link. **Status:** RESOLVED

- **Q:** Why is a text that changes length when lowered not marked?
  **A:** The positions in the lowered text would not match the original. _Rationale:_ an unmarked text is correct, and a wrong mark is not. _Rejected:_ marking by position in the lowered text. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Home]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Suggest]]
- [[website/src/Site/View/Unit]]
- [[website/test/Site/ViewTest]]
