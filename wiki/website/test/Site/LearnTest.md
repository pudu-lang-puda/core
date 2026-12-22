---
type: test
path: "website/test/Site/LearnTest.pudu"
fidelity: Active
tags: [test, website, learn]
aliases: [LearnTest, Learn Tests]
---

# LearnTest

## Purpose

Checks the learning section: a tutorial is read whole or refused, levels appear in teaching order and empty ones not at all, titles are escaped, and the page of a tutorial has one heading, its contents, and its neighbours.

Uses [[website/test/Site/Rules]] and checks [[website/src/Site/Learn/Lesson]], [[website/src/Site/Publish/Lessons]], and [[website/src/Site/View/Learn]].

## Cases

- **Reading.** A draft with a known level and every field is accepted, and its reading time is at least one minute. Drafts with an empty title, an empty description, and a level key the file does not know are refused, each with its reason.
- **Order.** Tutorials of three levels are listed in teaching order, and a level with no tutorials has no heading in the index. The contents decide the order inside a level.
- **Contents.** A tutorial page missing from the contents, and a contents entry with no page, each stop the read with the file's name.
- **Shown.** A title that holds markup is escaped in the banner, the index card, and the page. The page has one heading of level one, the contents, the sections, and only the neighbours it has.

## Invariants

- The fixture tutorials are built from one draft, so each case changes one field.

## Grill Log

- **Q:** Why check the empty levels at all?
  **A:** A heading with no cards under it reads as a gap in the course. _Rationale:_ the index must show only the levels that have a tutorial. _Rejected:_ a heading for every level. **Status:** RESOLVED

- **Q:** Why does a title with markup get its own case?
  **A:** A title is written into three places, and each one must escape it. _Rationale:_ one case checks all three. _Rejected:_ a check for the index alone. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Learn/Lesson]]
- [[website/src/Site/Publish/Lessons]]
- [[website/src/Site/View/Learn]]
- [[website/test/Site/Rules]]
