---
type: adr
status: accepted
date: 2026-12-21
tags: [adr, website]
aliases: [ADR-0007, Website Edge Rendering]
---

# ADR-0007: Website with static pages and edge-rendered explorer

## Context

The package needs a public site that carries its full API reference. No release is published yet, so the site describes the source tree at `main` and is not tied to a versioned artifact. The site must stay in the same repository as the package and must not add a dependency to the package.

## Decision

- `website/` is its own Pudu project, with its own `pudu.toml` and module root `Site`. The core package gains no dependency on the documentation generator.
- The articles and the API reference are published by `pudu-lang-docgen`, pinned to commit `1fa14533b9d32ee13aa14642d9b6439e032f2ec6`. The 0.1.1 release does not read doc comments placed above attributes, so the pin is required.
- The publisher, `Publish.pudu`, keeps the generator's bodies, navigation, and cross-reference index. It writes its own document for every page through `Site.View.Layout`. It also writes the hashed stylesheet and script, `_headers`, `links.json` (the links a browser may load ahead of a click), `robots.txt`, and `sitemap.xml` when `SITE_URL` is set.
- API pages are generated once per unit from `units.toml`, into `api/<unit>/`. A page's sidebar carries only its own unit. A single tree put about 190 KB of navigation in every page.
- The API explorer (`/explore`) and the not-found page are answered per request by a Pudu program, `Edge.pudu`, which uses `Std.Html`. `pudu build --native` compiles it to C11. The C is linked to WebAssembly with a small freestanding C runtime (`website/edge/runtime.c` and `website/edge/libc/`), and runs in a Cloudflare Worker designed for the limits of the free plan and using no paid feature. One WebAssembly instance serves one request. Memory is reclaimed by dropping the instance.
- Published files are served without starting the program. Only `/explore`, `/404`, and unmatched addresses start it. Addresses carry no `.html`.
- The Worker takes its response headers from the published shell, so the content policy has one source. The policy allows scripts from the site and the one inline theme script, by its SHA-256.
- The site is deployed as the Worker `puda-foundation`, designed for the limits of the free plan and using no paid feature, at its workers.dev address.
- The same compiled program and the same catalogue also run in the browser. The search dialog's worker loads them, so search answers as the reader types. The server renders the explorer and the not-found page, so the search still answers when the script cannot run. The browser's `suggest` route and the Worker's `explore` route are one program, and [[website/edge]] describes the shared request code.
- The program reads the catalogue as one file, `.build/catalogue.tsv`, through the runtime's file read. The search reads every line of it, so the catalogue is read in one piece.

## Alternatives considered

- Rewriting the views in the Worker's language. Rejected: two renderers would have to be kept equal.
- A container host. Rejected: not available on the free plan.
- A fully static site. Rejected: no server-side filtering of the catalogue.

## Consequences

- The explorer and the not-found page are complete without browser scripts. `site.js` only adds menus, panels, the theme switch, the contents filter, and the year.
- The build needs clang with a wasm32 target and `wasm-ld`. `edge/build.sh` looks for them in `LLVM_BIN`, which defaults to `/opt/homebrew/opt/llvm@17/bin`.
- The runtime must follow the C that the compiler emits. The host import is `edge.write`, and the exports are `edge_reserve` and `edge_render`. A compiler change that alters them requires a change to `runtime.c` and `worker.mjs` together.
- The free plan allows 10 ms of CPU per request. The catalogue is read in bulk, and each search scans every line of it, so the size of the catalogue bounds the cost of a request. Results are paged, 40 to a page, and only the answered page is decoded.
- Explorer answers are sent with `max-age=0` and revalidation, so a new catalogue reaches the next search at once.
- A custom domain is not attached yet. The site's canonical links, sitemap, feed, and robots file need `SITE_URL` set to that domain at build time. The search console's proof needs `SITE_VERIFICATION` at the same build.
- The blog's posts are Markdown files under `docs/blog/`. A post's category, date, and author are read from its declarations, and a post that cannot be read stops the build.

## Referenced by

- [[CHANGELOG]]
- [[decisions/_MOC]]
- [[handoffs/2026-12-21-website]]
- [[website/_MOC]]
- [[website/build]]
- [[website/edge]]
