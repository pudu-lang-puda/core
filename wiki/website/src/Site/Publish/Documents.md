---
type: module
path: "website/src/Site/Publish/Documents.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, publish]
aliases: [Documents publisher, Page documents]
---

# Documents

## Purpose

The complete HTML document of each published page: its frame, its body, its contents, and what search engines are told about its place.

Depends on [[website/src/Site/Blog/Post]], [[website/src/Site/Constants]], [[website/src/Site/Publish/Contents]], [[website/src/Site/Seo]], [[website/src/Site/Types]], [[website/src/Site/Learn/Lesson]], [[website/src/Site/View/Article]], [[website/src/Site/View/Blog]], [[website/src/Site/View/Layout]], and [[website/src/Site/View/Learn]]. [[website/programs/Publish]] uses it.

## Exports

- `MISSING: Str = "404.html"`: the page for an address nothing answers.
- `type Library = { site, shelves, posts, lessons }`: what the document of a page is drawn from.
- `completed(page: Docgen.Page, bodies: &Map[Str, Str]) -> Docgen.Page`: a page with its drawn body, when it has one. Otherwise an article keeps its body, and any other page has its reference tables' code runs shown.
- `addressOf(page: &Docgen.Page) -> Str`: the address of a page. `index.html` is `/`.
- `document(page: &Docgen.Page, library: &Library) -> Docgen.Artifact`: the full document, written with `<!doctype html>`.

## Behaviour

- **Post.** A page under `blog/` that is a post is drawn by [[website/src/Site/View/Blog]] in the `blogged` frame. Its trail is Home, Blog, and the post. Its neighbours are the posts before and after it in the newest-first order.
- **Tutorial.** A tutorial read by [[website/src/Site/Publish/Lessons]] is drawn by [[website/src/Site/View/Learn]] in the shelved frame. Its banner holds its level, title, and reading time, and its contents, sections, and neighbours are those of the shelved frame.
- **Shelved page.** A page in a folder with a table of contents is drawn by [[website/src/Site/View/Article]] in a frame named by its kind. It has its contents, its sections, its edit link when it comes from `docs/`, and its previous and next pages.
- **Wide page.** The home page is drawn in the `home` frame with the hero picture preloaded, and with the site's structured data. Any other page is drawn in the `wide` frame, with the article's structured data.
- **Description.** A page's description is its summary with backquotes and line breaks removed. A page without a summary gets a default that names the page and the package.
- **Not found.** The `404.html` document is not indexable and carries no structured data.

## Invariants

- Every indexable page has a canonical address when the build has one, through [[website/src/Site/Seo]].
- The document is written with the same frame, head, and masthead as every other page, through [[website/src/Site/View/Layout]].

## Grill Log

- **Q:** Why build the document from parts and not from one template string?
  **A:** Each part has its own rule, such as the trail or the metadata. _Rationale:_ a part can be tested alone. _Rejected:_ one large string. **Status:** RESOLVED

- **Q:** Why is a page's description taken from its summary?
  **A:** The summary is the page's own one-line statement. _Rationale:_ the search metadata and the description on the page need the same text. _Rejected:_ a separate description field for each page. **Status:** RESOLVED

- **Q:** Why does a reference table show its code runs?
  **A:** The generator writes backquotes in table cells, and a cell is read as text. _Rationale:_ a cell with an odd number of backquotes, or with markup in it, is left as written. _Rejected:_ rewriting every cell the same way. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Learn/Lesson]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Seo]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Learn]]
