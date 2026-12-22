---
type: module
path: "website/src/Site/View/Suggest.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, search]
aliases: [Suggest, Search results, Search dialog answer]
---

# Suggest

## Purpose

The answer the search dialog shows while someone types: a line of status, up to eight matches, and a last option that leads to every match in the explorer. It is the `suggest` route of [[website/programs/Edge]], which the Worker and the browser's search worker both run.

Depends on [[website/src/Site/Catalog/Entry]], [[website/src/Site/Catalog/Filter]], [[website/src/Site/Catalog/Kind]], [[website/src/Site/View/Explorer]], and [[website/src/Site/View/Parts]]. [[website/programs/Edge]] uses it.

## Exports

- `page(asked: &Request, found: &Found) -> Html`: the answer to what has been typed so far.

## Behaviour

- The status line has `role="status"`. It reads `Nothing matches <words>` when nothing matches, and names the kind when one is chosen, such as `Nothing matches <words> in functions`. It reads `Showing matches for <words>` when the answer is a correction. Otherwise it reads the explorer's count.
- Each match is a link with `role="option"`, an id counted from zero, `aria-selected="false"`, and `tabindex="-1"`. It shows the kind's tile, its name with the typed words marked, and a second line: `Function in Kit.Tensor` when it has an owner, or the kind's label and its summary, such as `Guide: <summary>`, when it has none.
- When there are more matches than the eight shown, a last option `See all N matches` links to the explorer's address for the same request.
- The options sit in a `role="listbox"` only when there is at least one option.

## Invariants

- Options are links, so the Tab key skips them. The field keeps the focus and names the active option, and [[website/assets]] moves through the options with the arrow keys.
- Every word the reader typed is shown as text.

## Grill Log

- **Q:** Why mark the matched parts in the list?
  **A:** A reader needs to see why a result matched, especially after a corrected word. _Rationale:_ without the mark, a suggested word looks like a random result. _Rejected:_ a plain list. **Status:** RESOLVED

- **Q:** Why offer a corrected word only when there are no matches?
  **A:** A suggestion above real results would push them down and hide them. _Rationale:_ the correction is a fallback, so results come first. _Rejected:_ a suggestion beside every query. **Status:** RESOLVED

- **Q:** Why are the options links and not buttons?
  **A:** The dialog's field keeps the focus, so the options must not take it. _Rationale:_ links are skipped by Tab, and the script moves an active option with the arrow keys. _Rejected:_ buttons that take focus. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/assets]]
- [[website/programs/Edge]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Parts]]
- [[website/test/Site/ViewTest]]
