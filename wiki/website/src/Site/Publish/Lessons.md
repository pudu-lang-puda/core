---
type: module
path: "website/src/Site/Publish/Lessons.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, publish, learn]
aliases: [Lessons publisher, Tutorials]
---

# Lessons

## Purpose

Finds the tutorials among the published pages, in the order that the contents of the learning section give them, and reads each one.

Depends on [[website/src/Site/Learn/Lesson]]. [[website/programs/Publish]] uses it.

## Exports

- `FOLDER: Str = "learn/"` and `INDEX: Str = "learn/index.html"`.
- `CONTENTS: Str = "learn/toc.yml"`: the contents that order the tutorials.
- `isLesson(page: &Docgen.Page) -> Bool`: whether a page is a tutorial. A page is a tutorial when its path is under `learn/` and it is not the index.
- `order(contents: Str) -> Result[Array[Str], Str]`: the file names in the order the contents list them.
- `read(pages: &Array[Docgen.Page], contents: Str) -> Result[Array[Lesson], Str]`: every tutorial, in the order of the contents.

## Behaviour

- The tutorials are the pages under `learn/` other than the index. Their order is the order of the entries in `learn/toc.yml`.
- A tutorial's title is its page title. Its summary is its description. Its level is read from its page's metadata, and its body is its page body without the first heading.
- Each tutorial is read with `Lesson.read`. Its reading time is computed there.

## Invariants

- A tutorial listed in the contents must exist as a page, and a tutorial page must be listed in the contents. Either mismatch stops the build.
- A tutorial that cannot be read stops the build, and the message names its file.
- The contents are read as written. No entry is sorted or dropped.

## Grill Log

- **Q:** Why does a tutorial missing from the contents stop the build?
  **A:** A tutorial outside the contents is not reached by the learning path, and readers would find it only by its address. _Rationale:_ the contents are the single list of the learning path. _Rejected:_ publishing it unlisted, which hides the mistake. **Status:** RESOLVED

- **Q:** Why is the order taken from the contents and not from the levels?
  **A:** Within one level the order of the lessons is part of the course, and the contents already hold it. _Rationale:_ one file decides the order, and the level only groups it. _Rejected:_ sorting by level and title, which loses the order inside a level. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Learn/Lesson]]
- [[website/src/Site/View/Learn]]
