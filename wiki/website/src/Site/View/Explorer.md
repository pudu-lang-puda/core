---
type: module
path: "website/src/Site/View/Explorer.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, explorer]
aliases: [Explorer, API explorer, Not found]
---

# Explorer

## Purpose

The API explorer and the not-found page. Both are complete HTML without a browser script: the search form goes to the explorer's address, and the results, the facets, and the pager are written for each request.

Depends on [[website/src/Site/Catalog/Entry]], [[website/src/Site/Catalog/Filter]], [[website/src/Site/Catalog/Kind]], and [[website/src/Site/View/Parts]]. [[website/src/Site/View/Reference]], [[website/src/Site/View/Suggest]], and [[website/programs/Edge]] use it.

## Exports

- `PATH: Str = "/explore"`: the address the explorer answers at.
- `address(asked: &Request) -> Str`: the explorer's address for a request.
- `form(asked: &Request) -> Html`: the search form, a heading that labels one field with its button in the same frame. It carries the kind and unit as hidden fields when they are set.
- `count(found: &Found) -> Str`: `N entries`, with `, page p of q` when there is more than one page.
- `page(asked: &Request, found: &Found, names: &Array[Str]) -> Html`: the explorer for one request.
- `wordsOf(path: Str) -> Str`: the words searched for an address nothing answers.
- `missing(path: Str, found: &Found) -> Html`: the not-found page with its close matches.

## Behaviour

- **Facets.** The kinds are a row of links under the field: `All kinds`, then each of the ten kinds with its plural. The units are a list at the side of the results, headed `Unit`: `All units`, then each unit name. Each choice is a link that resets the page to 1, and the one in force has `aria-current="true"`.
- **Results.** A count line with `role="status"`. A correction line when the answer is a correction, naming what was typed and what matched. An ordered list of results, each a row with its kind's tile, its name with the typed words marked, its place such as `Function in Kit.Tensor`, and its summary.
- **Layout.** The heading is centred above one field and its button, within 760 pixels. The unit list sits at the side in a 190-pixel column. On a narrow window the rows of kinds and units scroll sideways instead of wrapping.
- **Pager.** Previous and Next page links, only when there is more than one page.
- **Empty.** `Nothing matches`, with a link that searches every kind and unit.
- **Not found.** `Page not found`, the address that was asked for, up to eight close matches, and the search form.
- `wordsOf` takes the last segment of the path, removes `.html`, takes the last dotted part, and turns `-` and `_` into spaces. `/api/Kit.Tensor.matmul.html` gives `matmul`, and `/learn/get-started` gives `get started`.

## Invariants

- Every word and address from the request is written as text. The test checks the escaping of hostile input.
- The not-found page is answered with status 404 by [[website/programs/Edge]]. The explorer is answered with 200.

## Grill Log

- **Q:** Why does the not-found page search the last name of the path?
  **A:** An address usually names a declaration or an article. _Rationale:_ the last name is the likeliest target. _Rejected:_ searching the whole path. **Status:** RESOLVED

- **Q:** Why is the explorer drawn on the server and not in the browser?
  **A:** The explorer must work with no browser script. _Rationale:_ every answer is complete markup. _Rejected:_ a script that loads the catalogue for the page. **Status:** RESOLVED

- **Q:** Why does an empty answer offer to search every kind and unit?
  **A:** A kind or unit restriction is a likely reason for nothing to match. _Rationale:_ the link keeps the words and drops the restrictions. _Rejected:_ a message with no way out. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Edge]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Constants]]
- [[website/src/Site/View/Parts]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Suggest]]
- [[website/test/Site/ViewTest]]
