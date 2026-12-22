---
type: test
path: "website/test/Site/PublishTest.pudu"
fidelity: Active
tags: [test, website, publish]
aliases: [PublishTest, Publishing Tests]
---

# PublishTest

## Purpose

Checks what the publisher writes into each page and file: clean addresses, the metadata of a page with and without an address, the robots file and the sitemap, the compacted stylesheet and the script allowance, and the order of the contents.

Uses [[website/test/Site/Rules]] and checks [[website/src/Site/Assets]], [[website/src/Site/Seo]], [[website/src/Site/View/Article]], and [[website/src/Site/View/Layout]].

## Cases

- **Clean addresses.** A local address loses its file name and keeps its fragment. An index becomes its folder. Addresses elsewhere are left as they are. Only the `href` values change in markup.
- **Preview image.** The head carries the preview image's address, its size, its alt text, and the matching Twitter image tags.
- **Search metadata.** A known address gives a canonical link, and a description is escaped. Without an address no canonical link is invented. A hidden page gets `noindex`. The robots file names the sitemap only when there is an address. The sitemap lists every page, and a day only where one is known.
- **Assets.** Comments are removed, the version is put in, and the stylesheet keeps its rule order. The allowance is the exact digest of a fixed script. A name has 12 characters.
- **Contents.** Outer groups with no page are removed, and the list starts at the first choice.

## Invariants

- The allowance expectation is a fixed value. A change of the hash function or the encoding fails the test.

## Grill Log

- **Q:** Why is the canonical link left out without an address?
  **A:** A guessed address would be wrong on any host other than the guessed one. _Rationale:_ the case checks the absence. _Rejected:_ a default address in the test. **Status:** RESOLVED

- **Q:** Why compare the allowance with a fixed value?
  **A:** The policy must name the script's exact hash. _Rationale:_ a fixed value catches a change of the hash function or the encoding. _Rejected:_ comparing it with the same function's output. **Status:** RESOLVED

- **Q:** Why does the sitemap test give one page a day and another none?
  **A:** A page with no known day must not be given one. _Rationale:_ the test checks both forms in one expectation. _Rejected:_ a day for every page. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Assets]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Layout]]
- [[website/test/Site/Rules]]
