---
type: module
path: "website/src/Site/View/Learn.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, learn]
aliases: [Learn view, Learn index, Tutorial page]
---

# Learn

## Purpose

The index of the learning section and the page of a tutorial. The index lists tutorials as cards grouped by level. The page frames a tutorial through [[website/src/Site/View/Article]], so it has the same contents, trail, and sections as a guide.

Depends on [[website/src/Site/Learn/Lesson]], [[website/src/Site/View/Article]], [[website/src/Site/View/Card]], and [[website/src/Site/View/Parts]]. [[website/src/Site/Publish/Documents]] and [[website/programs/Publish]] use it.

## Exports

- `index(lessons: &Array[Lesson], version: Str) -> Html.Html`: the learning index.
- `page(lesson: &Lesson, article: &Article) -> Html.Html`: the page of a tutorial.

## Behaviour

- **Index.** A header with the title `Learn`, a short lead, and then one section per level that has tutorials, in the order of `LEVELS`. Levels with no tutorials are not written. Each section has a heading with the level's label, one sentence from its summary, and a list of cards. Each card is written by [[website/src/Site/View/Card]], with the tutorial's summary and its reading time as notes.
- Within a section the cards keep the order of the contents.
- **Page.** The page is the article frame from [[website/src/Site/View/Article]]. Its text opens with a banner that holds the level's label, the tutorial's title, and its reading time. Then the article's own body follows.
- The contents, the trail, the sections aside, and the previous and next links come from the article frame. The page has one heading, which is the title in the banner.

## Invariants

- A tutorial's title is the only heading of level one on its page.
- Titles and summaries are escaped by [[website/src/Site/View/Parts]] and `Std.Html`.
- The index holds a card for every tutorial and no other card.

## Grill Log

- **Q:** Why group the index by level and not by folder?
  **A:** The level is the reader's choice of where to start, and it is declared in each file. _Rationale:_ the index follows the same fact the reader uses. _Rejected:_ grouping by folder, which the level does not follow. **Status:** RESOLVED

- **Q:** Why is the title in the banner and not above the text?
  **A:** The banner is the place where the level, the title, and the reading time sit together. _Rationale:_ the reader sees the level before the first sentence. _Rejected:_ a plain heading, which would not show the level. **Status:** RESOLVED

- **Q:** Why does a tutorial page use the guide frame and not a new one?
  **A:** A tutorial is read in the same way as a guide, with the contents beside it. _Rationale:_ one frame is one thing to keep correct. _Rejected:_ a separate frame for tutorials. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/View/Article]]
- [[website/test/Site/LearnTest]]
