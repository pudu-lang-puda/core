---
type: module
path: "website/src/Site/View/Blog.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, blog]
aliases: [Blog view, Blog index, Post page]
---

# Blog

## Purpose

The index of the blog and the page of a post. Both are written inside the same frame as the rest of the site, through [[website/src/Site/View/Article]] for the sections and the trail.

Depends on [[website/src/Site/Assets]], [[website/src/Site/Blog/Post]], [[website/src/Site/Constants]], [[website/src/Site/Types]], [[website/src/Site/View/Article]], and [[website/src/Site/View/Card]]. [[website/src/Site/Publish/Posts]] and [[website/src/Site/Publish/Documents]] use it.

## Exports

- `FEED: Str = "/blog/feed.xml"`: where the Atom feed is published.
- `type Reading = { post, trail, sections, newer, older, editUrl }`: a post with what surrounds it. `newer` and `older` are optional links to the neighbouring posts.
- `index(posts: &Array[Post], version: Str) -> Html.Html`: the blog index.
- `page(reading: &Reading) -> Html.Html`: the page of a post.

## Behaviour

- **Index.** A header with the title `Blog`, a short lead, and a link to the feed. Then a list of cards. The first card carries `is-first` and is the newest post. Each card is written by [[website/src/Site/View/Card]], with its banner and the foundation's logo, its category, its title as the one link, its summary, and its date with the reading time.
- **Page.** The post's header is a banner that holds its category, its title, the author, and the date. The text holds the trail, the summary as the lead, and the body. Neighbouring posts appear as Newer and Older links when there are any. The sections aside comes from [[website/src/Site/View/Article]].
- The banner is the position-encoding picture from the home page, drawn by the stylesheet. It is the same on every build.

## Invariants

- A post has one title in its markup, the heading the page's own banner holds.
- Titles and summaries are escaped by [[website/src/Site/View/Parts]] and `Std.Html`. A title that holds markup is shown as text.
- A neighbour link appears only where a neighbour exists.

## Grill Log

- **Q:** Why draw the banner from the position and not at random?
  **A:** The same post must show the same banner on every build. _Rationale:_ a random banner changes each time the site is published. _Rejected:_ a random pattern. **Status:** RESOLVED

- **Q:** Why does the card reuse the home page banner?
  **A:** The blog should look like the rest of the site. _Rationale:_ one banner is one thing to keep correct. _Rejected:_ a new banner for the blog. **Status:** RESOLVED

- **Q:** Why does the card carry the logo and the page carry the title?
  **A:** On a card the link beside the logo already names the post, so the picture says nothing more. On a page the masthead already shows the logo above, so the banner carries the title. _Rationale:_ the same banner says the one thing that the place does not already say. _Rejected:_ the logo on every page. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Constants]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
- [[website/test/Site/BlogTest]]
