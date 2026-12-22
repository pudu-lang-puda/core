---
type: module
path: "website/src/Site/View/Card.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, view, card]
aliases: [Card, Banner, Logo cover]
---

# Card

## Purpose

The card that the blog index and the learning index share, with its banner. A card names one page: its banner, its label, its title, its summary, and one line of notes.

Depends on [[website/src/Site/Types]] and [[website/src/Site/View/Parts]]. [[website/src/Site/View/Blog]] and [[website/src/Site/View/Learn]] use it.

## Exports

- `type Card = { href, title, label, summary, notes }`: the address of the page, its title, its label, its summary, and one line of notes such as the date and reading time.
- `cover() -> H.Node`: the banner with the foundation's logo. It carries no text of its own.
- `banner(label: Str, title: Str) -> H.Node`: the banner of a page, with its label and title. The page view uses it at the head of a post or a tutorial.
- `card(item: &Card) -> H.Node`: the card, its banner, and its text.

## Behaviour

- The title is the one link in the card. Its link covers the whole card, so a click anywhere on the card opens the page.
- The banner is the position-encoding picture from the home page, drawn by the stylesheet, with the logo or the label on top of it.
- The label is escaped. A label that holds markup is shown as text.
- The notes are written as one line under the summary. Empty notes are not written.

## Invariants

- A card has one link to its page. The cover is not a link of its own.
- Titles, labels, and summaries are escaped by [[website/src/Site/View/Parts]] and `Std.Html`.

## Grill Log

- **Q:** Why does the title alone carry the link?
  **A:** Two links to the same page on one card are read twice by a screen reader and both are tab stops. _Rationale:_ one link covers the card for the pointer, and one link is what the keyboard reaches. _Rejected:_ a link on the banner and another on the title. **Status:** RESOLVED

- **Q:** Why do the blog and the learning index share one card?
  **A:** A post and a tutorial are both a page with a banner, a title, and a summary, so the reader should see them the same way. _Rationale:_ one card is one thing to keep correct. _Rejected:_ a card for each section. **Status:** RESOLVED

- **Q:** Why does the cover carry the logo and not the title?
  **A:** On an index the title is already the card's link, so the banner says only what is not said elsewhere. _Rationale:_ the picture adds the foundation's mark and nothing that repeats the text. _Rejected:_ the title in the banner, which would show it twice. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Learn]]
