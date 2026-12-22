---
type: test
path: "website/test/Site/BlogTest.pudu"
fidelity: Active
tags: [test, website, blog]
aliases: [BlogTest, Blog Tests]
---

# BlogTest

## Purpose

Checks the blog: a post is read whole or refused, posts are ordered newest first, and the index, the page, the feed, and the structured data of one post say the same thing.

Uses [[website/test/Site/Rules]] and checks [[website/src/Site/Blog/Post]], [[website/src/Site/Publish/Posts]], [[website/src/Site/Seo]], and [[website/src/Site/View/Blog]].

## Cases

- **Reading.** A date is written out in words, and the day survives being read. A post of one short body takes one minute. Six drafts are checked: a date that does not exist, a date that is not a date, an unknown category, an empty author, an empty description, and one valid draft that is accepted. Posts are ordered newest first.
- **Shown.** The index has one card marked as the first, escapes titles, and shows the logo in its banner. The page has one heading and only the neighbours it has. The feed is as new as its newest post, uses absolute addresses, and escapes titles. The structured data names the post and its publication moment.

## Invariants

- The fixture posts are built from one draft, so each case changes one field.

## Grill Log

- **Q:** Why is the feed's date the newest post's date?
  **A:** A feed's updated moment is the moment of its latest change. _Rationale:_ the newest post is the latest change to the blog. _Rejected:_ the build's date. **Status:** RESOLVED

- **Q:** Why is the valid draft in the refused list?
  **A:** The list holds every draft in order, and the last one must be accepted. _Rationale:_ one expectation then checks both the refusals and the acceptance. _Rejected:_ a separate test for the valid draft. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Publish/Posts]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Blog]]
- [[website/test/Site/Rules]]
