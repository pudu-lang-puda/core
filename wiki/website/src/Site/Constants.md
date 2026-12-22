---
type: module
path: "website/src/Site/Constants.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, constants]
aliases: [Constants, Site constants]
---

# Constants

## Purpose

The names, addresses, and public paths that more than one module uses. It imports nothing from `Site`.

## Exports

| Constant | Value |
| --- | --- |
| `SITE_NAME` | `PUDA Foundation` |
| `SITE_DESCRIPTION` | One sentence on the package: native machine learning written in Pudu, with tensors, differentiation, neural networks, training, and inference. |
| `ORGANIZATION_URL` | `https://github.com/pudu-lang-puda` |
| `REPOSITORY_URL` | `https://github.com/pudu-lang-puda/core` |
| `LICENSE_URL` | `https://www.apache.org/licenses/LICENSE-2.0` |
| `THEME_COLOR` | `#262626`, the masthead colour and the browser frame colour. |
| `FAVICON_PATH` | `/favicon.ico` |
| `ICON_PATH` | `/icon.svg` |
| `TOUCH_ICON_PATH` | `/apple-touch-icon.png` |
| `SMALL_ICON_PATH` | `/icon-192.png` |
| `LARGE_ICON_PATH` | `/icon-512.png` |
| `MANIFEST_PATH` | `/site.webmanifest` |
| `SOCIAL_IMAGE_PATH` | `/public/cover.png`, 1200 by 630, the art, shading, and logo of the blog's card cover. |
| `SOCIAL_IMAGE_ALT` | `The PUDA Foundation logo`, the caption of the preview image. |
| `LOCKUP_PATH` | `/public/lockup-dark.svg` |
| `FONT_PATH` | `/public/fonts/montserrat.woff2` |
| `HERO_PATH` | `/public/position-encoding.png` |
| `EXPLORER_PATH` | `/explore` |

## Invariants

- Icons sit at the root of the site, not under `/public/`. Browsers and search engines request them there without reading a page, so their addresses never change. The files come from the `icons/` folder through [[website/programs/Publish]].
- The other public paths start with `/public/`. [[website/src/Site/Assets]] adds the `?v=` digest to them.
- `EXPLORER_PATH` and the explorer's own `PATH` in [[website/src/Site/View/Explorer]] both hold `/explore`. They must be changed together. See the handoff.
- The explorer path is the one the Worker answers. See [[website/edge]].

## Grill Log

- **Q:** Why are the paths constants and not written where they are used?
  **A:** The masthead, the metadata, and the publisher all use the same files. _Rationale:_ one constant per path means one edit when a file moves. _Rejected:_ the same string in each view. **Status:** RESOLVED

- **Q:** Why is the frame colour the masthead's colour?
  **A:** On a phone the browser frame should match the header it sits above. _Rationale:_ the frame and the masthead are one surface. _Rejected:_ the page background. **Status:** RESOLVED

- **Q:** Why are icons at the root and not under `/public/`?
  **A:** Browsers ask for `/favicon.ico` and the touch icon without reading any page. _Rationale:_ a fixed root address keeps those requests working and needs no version in the name. _Rejected:_ a versioned `/public/` icon, which would change its address on every change to the icon. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/edge]]
- [[website/programs/Publish]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Brand/Palette]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Home]]
- [[website/src/Site/View/Layout]]
