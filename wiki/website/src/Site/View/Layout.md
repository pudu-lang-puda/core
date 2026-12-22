---
type: module
path: "website/src/Site/View/Layout.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, layout]
aliases: [Layout, Masthead, Footer, Search dialog]
---

# Layout

## Purpose

The document every page is written in: the head, the masthead with its menus, the content, the footer, and the search dialog. It also cleans the addresses of local links.

Depends on [[website/src/Site/Assets]], [[website/src/Site/Catalog/Kind]], [[website/src/Site/Constants]], [[website/src/Site/Seo]], [[website/src/Site/Types]], and [[website/src/Site/View/Parts]]. [[website/src/Site/View/Article]], [[website/src/Site/View/Blog]], [[website/src/Site/View/Home]], [[website/src/Site/View/Reference]], [[website/src/Site/View/Unit]], [[website/src/Site/Publish/Contents]], [[website/src/Site/Publish/Documents]], and [[website/src/Site/Publish/Posts]] use it.

## Exports

- `type Site = { url, year, verification, assets }`: what every page of one build shares. `verification` is empty when no search console gave one.
- `type Frame = { className, preloads }`: how a page asks to be framed. `className` is the page's class on the body, and `preloads` lists images to preload.
- `page(site: &Site, facts: &Seo.Facts, frame: &Frame, content: Html.Html) -> Html.Html`: the document.
- `clean(target: Str) -> Str`: the clean address of a local link.
- `cleaned(markup: Str) -> Str`: the markup with every `href` cleaned.

## Masthead and menus

- Six menu entries, each a `Menu` with its key, label, the path starts that belong to it, and its links: Learn, Projects, Docs, Blog, Community, and Foundation. The Learn menu links Get started, Tensors, Differentiation, Training, Neural networks, Attention, Inference, and All tutorials. The Blog entry has one link, so it is a direct link to `/blog/` and not a button. Projects links to the repository, the unit overviews, and the reference.
- The menu of the current page is marked `is-current`. A menu is a button that opens its list. A menu with more than eight links (`LONG`) is set in two columns, with the class `is-long`.
- The masthead holds the logo, the menus, a search form, a search button, the theme switch, and the menu toggle. The menu toggle is its only button that opens a panel. At 1180 pixels and below the search button keeps only its icon. The search form goes to the explorer, so it answers with no script.

## Search dialog

A `dialog` with the id `search-dialog`. Its form has a combobox field, a close button marked Esc, and a hidden `kind` field that is disabled until a kind is chosen. Its `data-load` attribute lists the three addresses the dialog's loader needs: the worker, the program, and the catalogue.

- A row of kind buttons: `All`, then Functions, Records, Modules, Guides, and Blog posts. Each has `data-kind` and `aria-pressed`, and the one in force is pressed.
- Before anything is typed, a `Go to` list of four links, each with what it finds, and a `Try a search` row of four words. Each word links to the explorer with that word as its query, and carries `data-try`.
- An answer area, `search-answer`, which stays hidden until the script fills it. A line at the foot names the keys: the arrows and Enter.

The form submits to the explorer, so the dialog still answers with no script.

## Head

- Charset, viewport with `viewport-fit=cover`, the inline theme script, a preload of the font, any image preloads of the frame, the stylesheet, and the script with `defer`.
- Icons: `favicon.ico` at 48 by 48, `icon.svg` for any size, the apple touch icon, the manifest, and the theme colour.
- The search console verification tag, on the home page only, when the build has one.
- The metadata from [[website/src/Site/Seo]].

## Footer

The logo and a line about the package. Three link columns: Learn, Docs, and Project. A base line with the year and the site name, and the licence link.

## Clean addresses

`clean` leaves external and `mailto:` addresses unchanged. `index.html` becomes `./`, `folder/index.html` becomes `folder/`, and `page.html` becomes `page`. A fragment is kept.

## Invariants

- Addresses in the frame start at the site's root, so one masthead serves every folder.
- The inline theme script is the one inline script the content policy allows. [[website/src/Site/Assets]] computes its hash.
- The year in the footer is written at build time and corrected by the browser script.

## Grill Log

- **Q:** Why does one masthead serve every folder?
  **A:** Addresses start at the site's root, so the menus are the same in every folder. _Rationale:_ one frame keeps the menu current everywhere. _Rejected:_ one masthead per folder. **Status:** RESOLVED

- **Q:** Why are some pages wide and others framed?
  **A:** The home page and the reference need the full width, and the articles and unit overviews need the contents beside them. _Rationale:_ each page says which frame it wants. _Rejected:_ one width for all pages. **Status:** RESOLVED

- **Q:** Why does the search form in the masthead go to the explorer?
  **A:** The form must answer when the script cannot run. _Rationale:_ the explorer is complete markup, so a plain submit gives a full answer. _Rejected:_ a form that only the script answers. **Status:** RESOLVED

- **Q:** Why is the verification tag written only on the home page?
  **A:** A search console looks for its proof on the home page. _Rationale:_ one tag is enough for the site, and the rest of the pages need none. _Rejected:_ the tag on every page. **Status:** RESOLVED

- **Q:** Why is there no contents button in the masthead?
  **A:** The contents belong to one article, so the article shows its own button above its trail. _Rationale:_ the masthead is the same on every page, and only framed articles have contents. _Rejected:_ a contents button in the masthead of every page. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/assets]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Seo]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Home]]
- [[website/src/Site/View/Parts]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Unit]]
- [[website/test/Site/PublishTest]]
