---
type: module
path: "website/src/Site/Reading.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, reading]
aliases: [Reading, Reading time]
---

# Reading

## Purpose

The reading time of a page of markup, in whole minutes. Posts in [[website/src/Site/Blog/Post]] and tutorials in [[website/src/Site/Learn/Lesson]] both show it, so the rule is kept in one place.

It imports nothing from `Site`.

## Exports

- `WORDS_PER_MINUTE: Int = 220`: the pace of an unhurried reader.
- `minutesOf(markup: Str) -> Int`: the minutes the markup takes to read.

## Behaviour

- Tags are removed before counting. Their attribute text is not counted, and neither is the text inside a tag.
- A word is a run of characters between white space. Entities such as `&amp;` count as one word each.
- The result is the word count divided by 220, rounded up. A page with no words still takes one minute.
- The result is never below one.

## Invariants

- The same markup always gives the same minutes. Nothing is read from the clock or the date.
- The function takes markup and returns a number. It holds no state.

## Grill Log

- **Q:** Why count words with the tags removed?
  **A:** Markup carries attributes and class names that no reader reads. _Rationale:_ the count should match the text a reader sees. _Rejected:_ counting every token in the source, which overstates long pages with many links. **Status:** RESOLVED

- **Q:** Why round up instead of down?
  **A:** A page of 230 words takes more than one minute, and rounding down would show one. _Rationale:_ the figure is a promise about the time needed. _Rejected:_ rounding down, which makes long pages look short. **Status:** RESOLVED

- **Q:** Why is the figure never zero?
  **A:** A zero reads as a missing value. _Rationale:_ the card shows the number as it stands. _Rejected:_ showing nothing for short pages. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Learn/Lesson]]
