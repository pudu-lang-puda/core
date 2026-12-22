---
type: module
path: "website/src/Site/Seo.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, seo]
aliases: [Seo, Metadata, JSON-LD, Sitemap]
---

# Seo

## Purpose

Writes what a page tells search engines and link previews about itself: the title, the description, the robots directive, the canonical link, the preview image, and structured data. It also writes the sitemap, the robots file, the web app manifest, and the structured data of posts.

Depends on [[website/src/Site/Constants]], [[website/src/Site/Types]], and [[website/src/Site/Blog/Post]]. [[website/src/Site/View/Layout]] and [[website/programs/Publish]] use it.

## Exports

- `type Facts = { title, description, path, indexable, structured }`: `path` starts with a slash. `structured` is an optional JSON-LD object.
- `type Listed = { path, changed }`: a page of the sitemap. `changed` is a day, or empty when no one recorded it.
- `head(siteUrl: Str, facts: &Facts) -> Array[H.Node]`: the metadata nodes of one page.
- `website(siteUrl: Str) -> Json`: a graph of the organization, the website with its search action, and the software record.
- `article(siteUrl, title, description, path, trail) -> Json`: a graph of a technical article and its breadcrumb list.
- `posting(siteUrl, post, trail) -> Json`: a graph of a blog posting and its breadcrumb list.
- `sitemap(siteUrl: Str, pages: &Array[Listed]) -> Str`: an XML sitemap. A `lastmod` is written only where `changed` is set.
- `manifest() -> Str`: the web app manifest, as indented JSON with a final newline.
- `robots(siteUrl: Str) -> Str`: `User-agent: *` with `Allow: /`, and a `Sitemap:` line when the address is set.

## Behaviour

- The title is `Title | PUDA Foundation`. The home page reads `PUDA Foundation | Title`.
- Open Graph type is `website` for the home page and `article` for every other page. The Twitter card is `summary_large_image`.
- Without `siteUrl`, the head carries the title, the description, the robots directive, the Open Graph type, site name, title, and description, and the Twitter card. Nothing else: no canonical link, no image address, and no structured data.
- With `siteUrl`, an indexable page gets a canonical link and `og:url`. Every page gets the preview image with its width, height, and alt text. Structured data is written when `structured` is set.
- An indexable page gets `index,follow,max-image-preview:large`. Any other gets `noindex,follow`. The not-found page is not indexable.
- A post's structured data names the foundation as author when the post's author is the foundation's name. Any other author is a person. The article section is the category's label.
- The JSON-LD text replaces `</` with `<\/` so it cannot end the script element.
- The manifest names the site, its short name `PUDA`, starts at `/`, and uses the site's theme colour. It lists the 192 and 512 PNG icons, and the 512 icon again as maskable.

## Invariants

- An address is never guessed. Without `siteUrl`, no address is written.
- The sitemap lists every page it is given. [[website/programs/Publish]] gives every published page except the not-found page.
- A `lastmod` is a day that the content records, never the day of the build. For a post, the day is the post's own. For the blog index, it is the newest post's day.
- The preview image is `/public/cover.png` at 1200 by 630. The head writes `og:image` with its width, height, and alt text, and `twitter:image` and `twitter:image:alt` with the same address and caption. The alt text is `SOCIAL_IMAGE_ALT`. The width and height in the head are those of the file.

## Grill Log

- **Q:** Why does the preview picture get a new name when it changes?
  **A:** The image is cached for a year, so a changed file under the old name would never reach a reader. _Rationale:_ a new name makes every cache fetch the new picture. _Rejected:_ keeping one name and shortening the cache time, which would load the picture on every page view. **Status:** RESOLVED

- **Q:** Why leave out canonical links when no address is set?
  **A:** A canonical link to a guessed address would send search engines to the wrong host. _Rationale:_ the address is set by the build, so the metadata waits for it. _Rejected:_ a default host. **Status:** RESOLVED

- **Q:** Why is the not-found page kept out of search?
  **A:** A missing address should not be indexed. _Rationale:_ an indexed error page would show a search result with no content. _Rejected:_ indexing it with no structured data. **Status:** RESOLVED

- **Q:** Why is a sitemap day only where one is known?
  **A:** Crawlers stop trusting a site whose dates are guessed. _Rationale:_ a build date would say that every page changed on every build. _Rejected:_ the build date for every page. **Status:** RESOLVED

- **Q:** Why does a foundation post name the foundation as its author?
  **A:** The posts are the foundation's, whoever wrote them. _Rationale:_ an organization is not a person, and a person record named after the foundation would be wrong. _Rejected:_ a person record for the foundation. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Layout]]
- [[website/test/Site/BlogTest]]
- [[website/test/Site/PublishTest]]
