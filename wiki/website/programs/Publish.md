---
type: program
path: "website/Publish.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [program, website, publish]
aliases: [Publish, Publish.pudu]
---

# Publish

## Purpose

Builds the published site: the generator's configuration and its unit stubs, the catalogue, the documents of every page, the assets, the feed, the sitemap, and the robots file. It runs the documentation generator, pinned in [[website/build]], and writes its own document for each page.

## Public surface

- Command `pudu run Publish.pudu`, from the `website/` folder. [[website/build]] runs it last.
- `SITE_URL`: the address the site is served at. One trailing slash is removed. Without it, pages carry no canonical link, no structured address, and no preview image address; no `sitemap.xml` and no `blog/feed.xml` are written; and the robots file has no `Sitemap:` line.
- `SITE_VERIFICATION`: the token a search console gives the owner. It is written as a `google-site-verification` meta tag on the home page only. Empty when unset.
- Reads: `../units.toml`, `site.json`, `docs/` (with its contents `docs/learn/toc.yml`) and `pages/` (the generator's content), `template/public/`, `icons/`, `assets/`, `edge/_headers`, `edge/program.mjs`, `assets/search.js`, `assets/links.json`, `assets/theme.js`, and `.build/edge.wasm` and `.build/catalogue.tsv`.
- Writes: `docgen.json` and one stub `pages/api/<unit>/index.md` per unit, both derived. It writes `.build/catalogue.tsv`, then `_site/`: the documents; `assets/site.<name>.css` and `assets/site.<name>.js` (the script is `site.js` and `dialog.js` in that order); `assets/search.<name>.js` (`edge/program.mjs` and `assets/search.js`); `assets/program.<name>.wasm`; `assets/catalogue.<name>.txt`; the icons at the root; `site.webmanifest`; `_headers`; `links.json`; `robots.txt`; `sitemap.xml` and `blog/feed.xml` when `SITE_URL` is set; and the generator's `xrefmap.yml`.
- Prints the diagnostics of the generator, then `published N pages and M catalogue entries`. On failure it prints `Publish.pudu: ` and the problem and exits with 1.

## What it draws

- `index.html` is drawn by [[website/src/Site/View/Home]], and `reference.html` by [[website/src/Site/View/Reference]].
- `explore.html` and `404.html` are shells. Each holds only the slot from [[website/src/Site/View/Shell]], which the Worker fills.
- Each unit's overview at `api/<unit>/index.html` is drawn by [[website/src/Site/View/Unit]].
- `blog/index.html` is drawn by [[website/src/Site/View/Blog]], and each post by the same view.
- `learn/index.html` is drawn by [[website/src/Site/View/Learn]] from the tutorials that [[website/src/Site/Publish/Lessons]] reads, one section per level that has tutorials. Each tutorial page is written through [[website/src/Site/Publish/Documents]].
- Articles and generated API pages keep the generator's bodies.
- Every page is written as a full document through [[website/src/Site/Publish/Documents]].
- Tables of contents come from [[website/src/Site/Publish/Contents]]. Declarations and their catalogue entries come from [[website/src/Site/Publish/Declarations]]. Posts and the feed come from [[website/src/Site/Publish/Posts]].

## Catalogue

Entries come from every unit's declarations, every guide under `learn/`, `community/`, and `foundation/`, and every post. A guide is kind `guide`, and a post is kind `article`. The text is written with [[website/src/Site/Catalog/Store]]: unit names, then the vocabulary, then one line per entry.

## Checks

- Each shell must hold the slot exactly once. Otherwise the build fails.
- Each catalogue entry's kind must be one that [[website/src/Site/Catalog/Kind]] knows. Otherwise the build fails.
- A post with a missing or bad field, an unknown category, or a date that does not exist stops the build, with the file's path.
- A tutorial missing from `learn/toc.yml`, a contents entry with no page, or a tutorial that cannot be read stops the build, with the file's path. See [[website/src/Site/Publish/Lessons]].
- `units.toml` must parse and declare at least one layer.
- Each catalogue line is produced by [[website/src/Site/Catalog/Entry]], so a malformed line cannot be written.

## Names

The search program, the catalogue, and the search worker are named by a 12-character SHA3-256 digest of their bytes. The stylesheet and the script are named by [[website/src/Site/Assets]], which uses SHA-256. The version of the public files is the same SHA-256 form, taken over the SHA3-256 digests of every resource the generator reads.

## Invariants

- `docgen.json`, `pages/`, `.build/`, and `_site/` are derived. None is edited by hand.
- The generator is pinned in `pudu.toml`. See [[website/build]].
- A unit's pages live in one folder. A unit's sidebar carries only that unit's modules.
- The search program and catalogue are written into `_site/` under content names, so a changed catalogue gets a new address.

## Grill Log

- **Q:** Why is the generator configuration written at build time?
  **A:** Units come from `units.toml`, and writing the configuration from it keeps the two equal. _Rationale:_ a stale `docgen.json` would generate pages for removed units. _Rejected:_ a committed `docgen.json`. **Status:** RESOLVED

- **Q:** Why does one build write one page per unit and not one page per module?
  **A:** The sidebar carries only a unit's own modules, so a unit page is the smallest complete unit of navigation. _Rationale:_ one tree of every unit cost about 190 KB on every page. _Rejected:_ one page per module at the top level. **Status:** RESOLVED

- **Q:** Why does the program draw some bodies itself?
  **A:** The home page, the reference index, the unit overviews, the blog index, and the shells are not articles. _Rationale:_ they need the unit facts, the layers, and the posts, which the generator does not hold. _Rejected:_ writing them as Markdown. **Status:** RESOLVED

- **Q:** Why is the catalogue written before the pages?
  **A:** The plan carries the catalogue to browsers, so the plan reads it from disk. _Rationale:_ the file is written first, and the planning step reads it by its path. _Rejected:_ writing it last. **Status:** RESOLVED

- **Q:** Why is the feed written only with a site address?
  **A:** A feed without an address has links that point nowhere. _Rationale:_ the same rule as the sitemap. _Rejected:_ a relative feed. **Status:** RESOLVED

## Referenced by

- [[decisions/ADR-0007-website-edge-rendering]]
- [[website/_MOC]]
- [[website/assets]]
- [[website/build]]
- [[website/edge]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Catalog/Store]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Home]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Shell]]
- [[website/src/Site/View/Unit]]
