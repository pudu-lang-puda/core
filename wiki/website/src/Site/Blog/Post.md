---
type: module
path: "website/src/Site/Blog/Post.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, blog]
aliases: [Post, Blog post]
---

# Post

## Purpose

A post of the blog, read from what its Markdown file declares about itself: its title, description, author, category, and date. Reading the post also gives its reading time.

Depends on [[website/src/Site/Reading]] and [[website/src/Site/Types]]. [[website/src/Site/Seo]], [[website/src/Site/View/Blog]], [[website/src/Site/Publish/Posts]], and [[website/src/Site/Publish/Documents]] use it.

## Exports

- `type Category = Announcement | Engineering | Community derives Show, Ord`.
- `type CategoryInfo = { key, label }`: the key a file names a category by, and the name readers see.
- `type Post = { path, title, summary, author, category, moment, minutes, body }`. `path` starts with a slash, `moment` is milliseconds, and `body` is markup.
- `type Draft = Overwrite[Omit[Post, {moment, minutes}], {category}, {category: Str, date: Str}]`: a post as its file declares it.
- `info(category: Category) -> CategoryInfo`.
- `read(draft: &Draft) -> Result[Post, Str]`: the post a draft makes, or the reason it is refused.
- `newest(posts: &Array[Post]) -> Array[Post]`: the posts, newest first.
- `dayOf(post: &Post) -> Str`: the day as `2026-02-03`.
- `dateOf(post: &Post) -> Str`: the day as `February 3, 2026`.
- `stampOf(post: &Post) -> Str`: the moment as RFC 3339 in UTC.

## Categories

| Category | Key | Label |
| --- | --- | --- |
| Announcement | `announcement` | Announcement |
| Engineering | `engineering` | Engineering |
| Community | `community` | Community |

## Behaviour

- `read` refuses a draft with an empty title, an empty description, or an empty author, with a category key it does not know, and with a date that is not exactly one existing day in `%Y-%m-%d`. A date is accepted only when it renders back to the same text, so `2026-02-30` is refused.
- The reading time is `Reading.minutesOf` of the body: the words with tags removed, divided by 220 and rounded up, never less than one minute.
- `newest` sorts by moment, newest first. Posts of one day keep the order of their titles.

## Invariants

- A post is read whole or refused. No default date, category, or author is supplied.
- The category facts are a `const` table keyed by the enum. `BY_KEY` is built from `info`.

## Grill Log

- **Q:** Why refuse a post without a date instead of using today?
  **A:** A post without a date would sort wrongly and show a false date. _Rationale:_ the date is part of the post's identity in the feed. _Rejected:_ a default date. **Status:** RESOLVED

- **Q:** Why a closed category and not free text?
  **A:** The index groups posts by category, and free text would make new groups without review. _Rationale:_ three categories cover the posts that are planned. _Rejected:_ any text as a category. **Status:** RESOLVED

- **Q:** Why is the reading time at least one minute?
  **A:** A zero reading time reads as a missing value. _Rationale:_ the card shows the number as it stands. _Rejected:_ leaving 0 for short posts. **Status:** RESOLVED

- **Q:** Why does a date have to render back to the same text?
  **A:** A date such as `2026-02-30` would otherwise be read as a day in the next month. _Rationale:_ rendering the parsed day and comparing it catches a day that does not exist. _Rejected:_ accepting any text the parser accepts. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Reading]]
- [[website/src/Site/Seo]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Home]]
- [[website/test/Site/BlogTest]]
