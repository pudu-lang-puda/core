---
type: config
path: "website/build.sh"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [config, website, build, deploy]
aliases: [Build, build.sh, wrangler.jsonc]
---

# Build and deploy

## Purpose

Describes the project file, the generator settings, the build script, the Worker configuration, and the folders the build reads. Together they produce `_site/` and `.build/`, which `wrangler.jsonc` deploys.

## Files

- `website/pudu.toml`: package `@pudu-lang-puda/website`, version `0.1.0`, language `>=0.1.5 <0.2.0`, source `src`, module root `Site`. Its one dependency is the `pudu-lang-docgen` package, from git at commit `1fa14533b9d32ee13aa14642d9b6439e032f2ec6`.
- `website/site.json`: the generator's settings. Content is `docs/**/*.md` and `docs/**/*.yml`, plus `pages/**/*.md`. The output is `_site`. The templates are `default` and `template`. Global metadata sets `_lang` to `en` and `_enableSearch` to `false`, because the site has its own search dialog.
- `website/build.sh`: runs `pudu install`, then `pudu run Lockup.pudu`, then `./edge/build.sh`, then `pudu run Publish.pudu`. It runs from the website folder.
- `website/edge/build.sh`: compiles `Edge.pudu` to C11 with `pudu build --native`, through a `cc` shim that keeps a copy of the emitted source. It builds that source and `runtime.c` for `wasm32` with clang, and links them with `wasm-ld` into `.build/edge.wasm`. It reads the tools from `LLVM_BIN`, which defaults to `/opt/homebrew/opt/llvm@17/bin`.
- `website/wrangler.jsonc`: the Worker `puda-foundation`, with `main` set to `edge/worker.mjs`. Assets come from `_site` under the binding `ASSETS`, with `html_handling` set to `auto-trailing-slash` and `not_found_handling` set to `none`. `run_worker_first` lists `/explore` and `/404`. Observability and `workers_dev` are on, and `preview_urls` is off. A rule reads `**/*.tsv` as data.
- `website/template/public/`: `fonts/montserrat.woff2` (8.3 KB) with `fonts/OFL.txt`, `position-encoding.png` (1,062 bytes), `banner.png` (1200 by 630, the social image, drawn at build time from `website/icons/banner.html`), `mark.svg`, `lockup-dark.svg`, and `lockup-light.svg`. The three SVG files, `mark.svg`, `lockup-dark.svg`, and `lockup-light.svg`, are written by [[website/programs/Lockup]].
- `website/icons/`: `favicon.ico`, `apple-touch-icon.png`, `icon-192.png`, `icon-512.png`, and `icon.svg`. [[website/programs/Lockup]] overwrites `icon.svg`. [[website/programs/Publish]] publishes all five at the root of the site.
- `website/.gitignore`: ignores `_site/`, `.docgen/`, `.wrangler/`, `.build/`, `deps/`, `pages/`, and `docgen.json`.

## Environment

- `SITE_URL`: the address the site is served at, with or without a trailing slash. It sets the canonical links, the preview image address, the sitemap, the feed, and the `Sitemap:` line of the robots file. Without it, none of these is written.
- `SITE_VERIFICATION`: the token a search console gives the owner. It is written as a `google-site-verification` meta tag on the home page.
- `LLVM_BIN`: the folder holding `clang` and `wasm-ld` for the edge build.

## Deployment

- The Worker is `puda-foundation`. It is designed for the limits of the Cloudflare free plan and uses no paid feature, at its workers.dev address.
- A custom domain is not attached yet. Once one is, the site is rebuilt with `SITE_URL` set to it, so that the canonical links, the sitemap, the feed, and the robots file name it.

## Invariants

- `docgen.json`, `pages/`, `.build/`, and `_site/` are derived. None is edited by hand. [[website/programs/Publish]] writes the first two at build time.
- The build order matters. The logo files come first, because the publisher reads them. The edge program comes before the publisher, because the publisher bundles the program and the catalogue into the search. The publisher writes the catalogue into `.build/`.
- `_site/` and `.build/` are deployed together. A rebuild of one without the other leaves the Worker and the shells out of step.
- The generator is pinned in `pudu.toml` only. A change of pin is a decision and a change of [[decisions/ADR-0007-website-edge-rendering]].

## Grill Log

- **Q:** Why pin the generator to a commit?
  **A:** The 0.1.1 release does not read doc comments placed above attributes, and the site needs them. _Rationale:_ a pinned commit keeps the output the same from build to build. _Rejected:_ a floating dependency on the default branch. **Status:** RESOLVED

- **Q:** Why does the Worker serve the published files itself and run the program only for two routes?
  **A:** Static pages need no program, and only search and the not-found page depend on the catalogue. _Rationale:_ fewer requests pay the CPU budget. _Rejected:_ rendering every page at the edge, which would need a second renderer. **Status:** RESOLVED

- **Q:** Why is the icon set in `icons/` and not in `template/public/`?
  **A:** Browsers ask for the icons at the root of the site, and their addresses must not change. _Rationale:_ the publisher writes the icon files at the root, so the address is fixed by the build and not by the folder. _Rejected:_ icons under `/public/`. **Status:** RESOLVED

- **Q:** Why is the search dialog's script loaded from the same build as the pages?
  **A:** The dialog needs the program and the catalogue of the same build, or its answers would not match the explorer. _Rationale:_ the publisher names them by content and lists them in the dialog's `data-load` attribute. _Rejected:_ a separate deployment of the catalogue. **Status:** RESOLVED

## Referenced by

- [[decisions/ADR-0007-website-edge-rendering]]
- [[handoffs/2026-12-21-website]]
- [[website/_MOC]]
- [[website/edge]]
- [[website/programs/Edge]]
- [[website/programs/Lockup]]
- [[website/programs/Publish]]
