---
type: module
path: "website/src/Site/Publish/Posts.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, publish, blog]
aliases: [Posts publisher, Atom feed]
---

# Posts

## Purpose

Finds the posts among the published pages, reads each one, and writes the Atom feed that announces them.

Depends on [[website/src/Site/Blog/Post]], [[website/src/Site/Constants]], [[website/src/Site/View/Blog]], and [[website/src/Site/View/Layout]]. [[website/programs/Publish]] uses it.

## Exports

- `FOLDER: Str = "blog/"` and `INDEX: Str = "blog/index.html"`.
- `isPost(page: &Docgen.Page) -> Bool`: whether a page is a post. A page is a post when its path is under `blog/` and it is not the index.
- `read(pages: &Array[Docgen.Page]) -> Result[Array[Post], Str]`: every post, newest first. A post that cannot be read stops the build.
- `feed(address: Str, posts: &Array[Post]) -> Str`: the Atom feed of the site at `address`.

## Behaviour

- A post's title is its page title. Its summary is its description. Its author, category, and date come from its page's metadata.
- The post's body is its page body without the first heading, because the post's own page opens with its title.
- The feed's title is the site name followed by `blog`. Its self link is `/blog/feed.xml`, its alternate is `/blog/`, and its `updated` is the newest post's moment.
- Each entry has the title, the alternate link, the identifier as the address, the published and updated moments, the author, and the summary. Titles and summaries are escaped by the XML writer.

## Invariants

- The feed is written only when the build has a site address. Its links are absolute.
- A post's moments in the feed and on the page are the same moment.

## Grill Log

- **Q:** Why does a post with a bad date stop the build?
  **A:** One bad post would otherwise publish a feed with a wrong entry. _Rationale:_ the feed is read by other services, so it must be right. _Rejected:_ skipping the post. **Status:** RESOLVED

- **Q:** Why is the feed written only with a site address?
  **A:** A feed without an address has links that point nowhere. _Rationale:_ the same rule as the sitemap in [[website/src/Site/Seo]]. _Rejected:_ a relative feed. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Layout]]
- [[website/test/Site/BlogTest]]
