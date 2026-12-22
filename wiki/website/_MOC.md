---
type: moc
tags: [moc, website]
aliases: [Website, Site MOC]
---

# Website

The public site under `website/`. It is a separate Pudu project with module root `Site`. Its articles and API reference are published by `pudu-lang-docgen`, pinned to one commit. A blog reads its posts from Markdown. The API explorer, the search suggestions, and the not-found page are answered by one Pudu program. The program runs as WebAssembly in a Cloudflare Worker, and in the browser's search worker, so the search answers as the reader types. The site is deployed as the Worker `puda-foundation`, designed for the limits of the free plan and using no paid feature, and no custom domain is attached yet. The decision is recorded in [[decisions/ADR-0007-website-edge-rendering]].

## Pages

| Page | Summary |
| --- | --- |
| [[website/build]] | `pudu.toml`, `site.json`, `build.sh`, `edge/build.sh`, `wrangler.jsonc`, `template/public`, and `icons/`. |
| [[website/assets]] | The seven stylesheets, the scripts, the theme script, the search worker, the prefetch rules, the design, and the motion and device rules. |
| [[website/edge]] | The Worker, the shared request code, the C runtime, the request protocol, the routes, and the warm-up. |
| [[website/programs/Publish]] | Writes the generator configuration, the stubs, the catalogue, the documents, the assets, the feed, the sitemap, and the robots file. |
| [[website/programs/Lockup]] | Writes the brand SVG files: the mark, the lockups, and the icon. |
| [[website/programs/Edge]] | Answers the explorer, the suggestions, and the not-found page. |
| [[website/src/Site/Assets]] | Joins and names the stylesheet and script, and builds the inline script allowance and the search addresses. |
| [[website/src/Site/Constants]] | Site name, repository and organization addresses, the icon and public paths, and the explorer address. |
| [[website/src/Site/Seo]] | Page metadata, structured data for the site, articles and posts, the sitemap, the robots file, and the manifest. |
| [[website/src/Site/Types]] | Shared link shape, and the templates for the factory table, the page, and the answer. |
| [[website/src/Site/Brand/Palette]] | Brand colours used by the generated artwork. |
| [[website/src/Site/Brand/Mark]] | The P mark, the lockups, and the square icon as SVG. |
| [[website/src/Site/Catalog/Entry]] | One tab-separated catalogue line: its seven fields, its summary cut, and its belonging to a kind and a unit. |
| [[website/src/Site/Catalog/Kind]] | The ten catalogue kinds, their keys, labels, and tile letters. |
| [[website/src/Site/Catalog/Words]] | Splits names into words and finds the nearest known word for a misspelling. |
| [[website/src/Site/Catalog/Store]] | The catalogue text: unit names, vocabulary, and entry lines. |
| [[website/src/Site/Catalog/Filter]] | Reads a request from a query string and returns one page of matches, ranked and corrected. |
| [[website/src/Site/Blog/Post]] | Reads a blog post from its declarations, with closed categories and reading time. |
| [[website/src/Site/Reading]] | The reading time of a page of markup, at 220 words a minute, rounded up. |
| [[website/src/Site/Learn/Lesson]] | Reads a tutorial from its declarations: its title, description, and closed level. |
| [[website/src/Site/View/Card]] | The banner, the logo cover, and the card that the blog and the learning index share. |
| [[website/src/Site/View/Learn]] | The learning index by level, and the page of a tutorial inside the article frame. |
| [[website/src/Site/Publish/Lessons]] | Finds the tutorials in the order of the learning contents and reads each one. |
| [[website/programs/Examples]] | Runs every printed program in the learning section and the blog, and compares its output with the printed output. |
| [[website/src/Site/Facts/Units]] | Layers and active units read from `units.toml`. |
| [[website/src/Site/View/Layout]] | The HTML document, the masthead and its menus, the search dialog, the icons, the footer, and link cleaning. |
| [[website/src/Site/View/Parts]] | Shared `Std.Html` helpers: text, boxes, links, buttons, prose, marked matches, the search icon, the letter tile, and the place phrase. |
| [[website/src/Site/View/Article]] | The article frame: contents with its filter, breadcrumb, text, neighbours, and the sections aside. |
| [[website/src/Site/View/Explorer]] | The explorer, its facets, its results and pager, and the not-found page. |
| [[website/src/Site/View/Suggest]] | The answer of the search dialog, with matched parts marked. |
| [[website/src/Site/View/Blog]] | The blog index, the post cards, and the page of a post. |
| [[website/src/Site/View/Home]] | The home page: the stories row, the install panel, and the measurements. |
| [[website/src/Site/View/Reference]] | The API reference index, grouped by area. |
| [[website/src/Site/View/Unit]] | One unit's overview: summary, area, requirements, and modules by folder. |
| [[website/src/Site/View/Shell]] | The one slot a published shell carries, filled by the Worker. |
| [[website/src/Site/Publish/Contents]] | Tables of contents and trails for the published pages. |
| [[website/src/Site/Publish/Declarations]] | The generator configuration, the stubs, and the declarations as catalogue entries. |
| [[website/src/Site/Publish/Documents]] | The full HTML document of each published page, and its structured data. |
| [[website/src/Site/Publish/Posts]] | Finds and reads the posts, and writes the Atom feed. |

## Dependency layers

Each `Site` module with the `Site` modules it imports, read from the `import` lines. A module imports only from its own layer or below. `Std` and the generator's and validator's modules are not listed.

- **Layer 0, no `Site` imports:** [[website/src/Site/Assets]], [[website/src/Site/Constants]], [[website/src/Site/Brand/Palette]], [[website/src/Site/Catalog/Words]], [[website/src/Site/Facts/Units]], [[website/src/Site/Reading]], [[website/src/Site/Types]], and [[website/src/Site/View/Shell]].
- **Layer 1:** [[website/src/Site/Brand/Mark]] (Palette, Types), [[website/src/Site/Catalog/Entry]] (Words), [[website/src/Site/Catalog/Kind]] (Types), [[website/src/Site/Blog/Post]] (Reading, Types), [[website/src/Site/Learn/Lesson]] (Reading), [[website/src/Site/View/Parts]] (Types, Catalog.Kind), and [[website/src/Site/View/Article]] (Types, Parts).
- **Layer 2:** [[website/src/Site/Catalog/Store]] (Entry, Words), [[website/src/Site/Seo]] (Post, Constants, Types), [[website/src/Site/View/Card]] (Types, Parts), [[website/src/Site/View/Home]] (Post, Constants, Parts), and [[website/src/Site/View/Unit]] (Units, Parts).
- **Layer 3:** [[website/src/Site/Catalog/Filter]] (Entry, Kind, Store, Words, Types), [[website/src/Site/View/Layout]] (Assets, Constants, Seo, Types, Catalog.Kind, Parts), [[website/src/Site/View/Blog]] (Assets, Post, Constants, Types, Article, Card), and [[website/src/Site/View/Learn]] (Lesson, Article, Card, Parts).
- **Layer 4:** [[website/src/Site/View/Explorer]] (Entry, Filter, Kind, Parts).
- **Layer 5:** [[website/src/Site/View/Reference]] (Filter, Units, Explorer, Parts) and [[website/src/Site/View/Suggest]] (Entry, Filter, Kind, Explorer, Parts).
- **Programs:** [[website/programs/Lockup]] imports Mark. [[website/programs/Edge]] imports Filter, Store, Explorer, and Suggest, and does not import the documentation generator. [[website/programs/Publish]] imports the publishing modules, the views, the facts, the catalogue, the assets, and the generator.
- **Publishing:** [[website/src/Site/Publish/Contents]] (Units, Types, Article, Layout), [[website/src/Site/Publish/Declarations]] (Entry, Units, Layout, Unit), [[website/src/Site/Publish/Lessons]] (Lesson), [[website/src/Site/Publish/Posts]] (Post, Constants, Blog, Layout), and [[website/src/Site/Publish/Documents]] (Post, Lesson, Constants, Contents, Seo, Types, Article, Blog, Layout, Learn).
- **Host:** [[website/edge]] (`edge/worker.mjs`, `edge/program.mjs`, `edge/runtime.c`) imports no Pudu module. It reads the compiled program, the catalogue file, and the shell's slot text.

## Design

Neutral greys carry the page. Green marks actions and links. Blue marks the release notice and the band on the home page. The masthead is charcoal, and the browser frame takes the same colour. The contents column is white with a hairline. Headings and menus use one static Montserrat Regular subset. Marketing and blog text uses Helvetica and Arial, and docs use the system font. The details are on [[website/assets]].

## Tests

| Test | Summary |
| --- | --- |
| [[website/test/Site/CatalogTest]] | Kinds, catalogue lines, search filtering, ranking and paging, correction, the catalogue text, and the units manifest, which refuses an active unit on an undeclared layer. |
| [[website/test/Site/ViewTest]] | Escaping in the explorer and the dialog, the marked text, the shell slot, and unit tiers. |
| [[website/test/Site/PublishTest]] | Clean addresses, search metadata, robots and sitemap, asset compaction and allowance, and contents. |
| [[website/test/Site/BlogTest]] | Post reading and refusal, post order, and the index, page, feed, and structured data of a post. |
| [[website/test/Site/LearnTest]] | Tutorial reading and refusal, teaching order and empty levels, escaped titles, and the page's one heading, contents, and neighbours. |
| [[website/test/Site/Rules]] | The test helper that builds and runs the fact-record rules. |

## Referenced by

- [[00-INDEX]]
- [[CHANGELOG]]
- [[decisions/ADR-0007-website-edge-rendering]]
- [[handoffs/2026-12-21-website]]
- [[website/assets]]
- [[website/build]]
- [[website/edge]]
- [[website/programs/Edge]]
- [[website/programs/Lockup]]
- [[website/programs/Publish]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Brand/Mark]]
- [[website/src/Site/Brand/Palette]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Catalog/Store]]
- [[website/src/Site/Catalog/Words]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Facts/Units]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Declarations]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Seo]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Home]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
- [[website/src/Site/View/Reference]]
- [[website/src/Site/View/Shell]]
- [[website/src/Site/View/Suggest]]
- [[website/src/Site/View/Unit]]
- [[website/test/Site/BlogTest]]
- [[website/test/Site/CatalogTest]]
- [[website/test/Site/PublishTest]]
- [[website/test/Site/Rules]]
- [[website/test/Site/ViewTest]]
