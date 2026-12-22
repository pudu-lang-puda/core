---
type: module
path: "website/src/Site/Learn/Lesson.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, learn, lesson]
aliases: [Lesson, Tutorial]
---

# Lesson

## Purpose

A tutorial of the learning section, read from what its Markdown file declares about itself: its title, description, and level. A tutorial has no date. It is kept current rather than published once.

Depends on [[website/src/Site/Reading]]. [[website/src/Site/Publish/Lessons]], [[website/src/Site/View/Learn]], and [[website/src/Site/Publish/Documents]] use it.

## Exports

- `type Level = Basic | Intermediate | Advanced | Background derives Show, Ord`.
- `type LevelInfo = { key, label, summary }`: the key a file names a level by, the name readers see, and one sentence on who the level is for.
- `LEVELS: Array[Level]`: the levels in teaching order, from basic to background.
- `info(level: Level) -> LevelInfo`.
- `type Lesson = { path, title, summary, level, minutes, body }`. `path` starts with a slash, and `body` is markup.
- `type Draft = Overwrite[Omit[Lesson, {minutes}], {level}, {level: Str}]`: a tutorial as its file declares it, with the level as text.
- `read(draft: &Draft) -> Result[Lesson, Str]`: the tutorial a draft makes, or the reason it is refused.

## Levels

| Level | Key | Label |
| --- | --- | --- |
| Basic | `basic` | Basics |
| Intermediate | `intermediate` | Intermediate |
| Advanced | `advanced` | Advanced |
| Background | `background` | Background |

## Behaviour

- `read` refuses a draft with an empty title, an empty description, or a level key it does not know. Nothing is defaulted.
- `minutes` is `Reading.minutesOf` of the body.
- The level facts are a `const` table keyed by the enum. `BY_KEY` is built from `info`, so a key is read in one place.

## Invariants

- A tutorial is read whole or refused. No default level or title is supplied.
- The order of `LEVELS` is the order of the learning path. Empty levels are kept in the list and left out of the index by [[website/src/Site/View/Learn]].

## Grill Log

- **Q:** Why is the level declared in the file and not by folder?
  **A:** A tutorial can move from one level to another as its content changes, and the level then changes without changing its address. _Rationale:_ addresses are shared links and must not move when a tutorial is revised. _Rejected:_ one folder per level, which would move the file, and its address, on every change of level. **Status:** RESOLVED

- **Q:** Why are there no dates?
  **A:** Tutorials are kept current, not published once. A date would say when the text was first written and would be wrong after the next revision. _Rationale:_ the reader needs to know the text is current, which the build guarantees, and not when it was first written. _Rejected:_ a date from the file, which goes stale. **Status:** RESOLVED

- **Q:** Why does a tutorial without a level stop the build?
  **A:** A tutorial with no level cannot be placed in the index. _Rationale:_ a tutorial that is not placed is missing from the learning path. _Rejected:_ a default level, which would put it in the wrong place. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Publish/Lessons]]
- [[website/src/Site/View/Learn]]
- [[website/test/Site/LearnTest]]
