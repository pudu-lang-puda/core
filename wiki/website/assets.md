---
type: module
path: "website/assets"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, assets, design]
aliases: [Assets folder, Stylesheets, site.js, dialog.js]
---

# Assets and design

## Purpose

The browser files of the site and the design they carry. [[website/src/Site/Assets]] joins and names the stylesheet and the script at build time. [[website/programs/Publish]] writes the outputs. The files are read in the order given below.

## Files

- `website/assets/1-base.css`: tokens, the two fonts, the safe-area insets, and the parts every page shares.
- `website/assets/2-frame.css`: the masthead, the footer, and the page frame.
- `website/assets/3-article.css`: the docs layout, the contents column, the article, and the neighbours.
- `website/assets/4-views.css`: the home page, the reference, the explorer, the unit overview, and the not-found page.
- `website/assets/5-blog.css`: the blog index, the cards, the post banner, the post page, and the levels of the tutorials, whose index and banner share the blog's cards.
- `website/assets/7-search.css`: the search dialog, the explorer's heading, field, kinds, and results, and the letter tiles and kind buttons they share. It is joined before `6-touch.css`, so the touch rules have the last word.
- `website/assets/6-touch.css`: the rules for touch screens, which apply where the pointer is coarse.
- `website/assets/site.js`: browser enhancements for the page: menus, the panels, the theme switch, the contents filter, the section marker, the copy buttons, the year, the progress line, and the way back up. Every page works without it.
- `website/assets/dialog.js`: the search dialog. It opens with `/` or Ctrl/Cmd+K, loads its worker when the pointer reaches its button, and lists matches as the reader types. Its kind buttons narrow the search, and its words to try fill the field. Arrow keys move through the options, a pointer over an option selects it, Enter opens the selected option, and Escape closes the dialog.
- `website/assets/search.js`: the search dialog's worker. It takes the typed text and the kind, and returns the answer of the `suggest` route. Published as one script with `edge/program.mjs` in front of it.
- `website/assets/theme.js`: the theme script. It runs inline, before the first paint. It sets `data-theme` from storage or from the system setting, and sets `data-script` on the page, which the stylesheet uses to show the script-only controls.
- `website/assets/links.json`: the speculation rules that let a browser prerender the links a reader is likely to follow. The explorer is excluded.

## Build outputs

- The seven stylesheets are joined in the order `Publish.pudu` sets: 1-base, 2-frame, 3-article, 4-views, 5-blog, 7-search, and 6-touch. Later rules win. `Assets.compact` removes comments and indentation, and `{{version}}` is replaced with the digest of the public files. The result is `assets/site.<name>.css`, named by the SHA-256 of its text.
- `site.js` and `dialog.js` are joined with a line break, not minified, as `assets/site.<name>.js`.
- `search.js` follows `edge/program.mjs` in one file, `assets/search.<name>.js`. The program is `assets/program.<name>.wasm`, and the catalogue is `assets/catalogue.<name>.txt`. Each name is the SHA3-256 of its bytes.
- `theme.js` is trimmed and written inline in every page. Its SHA-256 is the one inline script the content policy allows.
- `_headers` is copied from `edge/_headers`, with `{{theme}}` replaced by the allowance of the inline script.
- `links.json` is copied unchanged, and the publisher writes the icons at the root, `site.webmanifest`, `robots.txt`, `sitemap.xml`, and `blog/feed.xml` when a site address is set.
- Addresses under `/public/` carry `?v=` and the digest of every public file. The font is addressed the same way.

## Design

- Neutral greys carry the page. The action colour is green, and the hover colour of an action is a darker green.
- The release notice uses the blue token. The band on the home page is a blue gradient.
- The masthead and the browser frame use the charcoal `#262626`.
- Headings and menus use one static Montserrat Regular (weight 400) subset of 8.3 KB, `fonts/montserrat.woff2`, under the OFL licence in `fonts/OFL.txt`. Marketing and blog text is set in Helvetica and Arial at 18px and 28px. Docs use the system font. The stylesheet declares a stand-in face from local Arial with `size-adjust` 114%, so the swap moves nothing.
- The position-encoding picture, 1,062 bytes, is the background of the home page hero and of each blog banner. It is drawn pixelated.
- The search dialog is centred in the window at a fixed size of at most 680 by 600 pixels, so it does not move as matches come and go. Its results scroll inside it.
- Result rows and suggestions show a letter tile for each kind. The kinds are a row of buttons in the dialog and of links in the explorer, and the one in force is marked.

## Layout and devices

- The safe-area insets of the screen (`env(safe-area-inset-*)`) pad the page and place the back-to-top button. The page asks for `viewport-fit=cover` in the viewport.
- The layout has one breakpoint, at 960 CSS pixels: below it the menus and the contents fold behind buttons. At 1180 pixels and below, the search button keeps only its icon.
- An unfolded phone, between 600 and 760 CSS pixels wide, shows the three- and four-column lists in two columns.
- A phone on its side, under 480 pixels high in landscape, has its masthead in the flow of the page and more room in the hero.
- The stylesheet hides the masthead, the footer, the contents, the sections, the neighbours, and the copy buttons when a page is printed.
- At 760 pixels wide or less, or 480 pixels high or less, the search dialog fills the window and keeps the safe-area insets.
- The screen sizes the layouts are designed for, in CSS pixels: 320x568, 323x792, 360x780, 375x667, 402x874, 412x923, 440x956, 466x678 and 669x951 (a folding phone closed and open, and both turned sideways), 619x720, 692x717, 874x402, 768x1024, 984x1092, 1280x720, and 1920x1080.

## Motion

- The page's entrance and scroll animations, and the view transitions between pages, are written only where the reader has not asked for less motion (`prefers-reduced-motion: no-preference`).
- A progress line grows along the top edge of the page while the next page loads. `site.js` sets the state on navigation, and it clears when the page is shown again.

## Invariants

- Files under `/assets/` carry a content digest in their names. Files under `/public/` are addressed with `?v=` and a digest of every public file. Both folders are sent with `Cache-Control: public, max-age=31536000, immutable`.
- The content policy allows scripts from the site and the one inline theme script, by its hash. No other inline script is allowed.
- The footer year is written at build time in a `time` element with `data-year`. `site.js` sets it again from the browser's calendar.
- The copy buttons on code blocks work on the code the generator writes for fenced code. The generator wraps each fence in `.code-block` with a `copy` button, and `site.js` handles those buttons.
- Every page can be read and followed without `site.js` or `dialog.js`. The search form in the masthead goes to the explorer.

## Grill Log

- **Q:** Why one file for style and one for script?
  **A:** Each file costs one request, and one request each is the fewest that keeps the two apart. _Rationale:_ fewer requests load sooner on a slow link. _Rejected:_ one file per stylesheet or per script. **Status:** RESOLVED

- **Q:** Why are the names tied to the content digest?
  **A:** A changed file must not be served from a year-long cache under its old name. _Rationale:_ the name is the version, so the cache can be immutable and still correct. _Rejected:_ a version number typed by hand. **Status:** RESOLVED

- **Q:** Why is the theme script hashed rather than moved to a file?
  **A:** It must run before the first paint, and a file would arrive after it. _Rationale:_ an inline script with a hash in the policy runs first and nothing else inline is allowed. _Rejected:_ a `unsafe-inline` policy. **Status:** RESOLVED

- **Q:** Why is the search loaded when someone reaches for it, and not with the page?
  **A:** The program and the catalogue are large next to the page, and most visitors never search. _Rationale:_ the dialog loads its worker on the first pointer move over its button or the first open. _Rejected:_ loading the search with every page. **Status:** RESOLVED

- **Q:** Why is motion written only without the reduced-motion preference?
  **A:** Motion is decoration, and a reader who asked for less should not get it. _Rationale:_ the stylesheet checks the preference before it adds any animation or transition. _Rejected:_ motion on every page. **Status:** RESOLVED

- **Q:** Why does the search dialog have a fixed size?
  **A:** Matches come and go as the reader types, and a dialog that grew with them would move the field under the reader's hand. _Rationale:_ a fixed frame with a scrolling answer keeps the field still. _Rejected:_ a dialog that grows with its answer. **Status:** RESOLVED

## Referenced by

- [[decisions/ADR-0007-website-edge-rendering]]
- [[handoffs/2026-12-21-website]]
- [[website/_MOC]]
- [[website/edge]]
- [[website/programs/Publish]]
- [[website/src/Site/Assets]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Suggest]]
