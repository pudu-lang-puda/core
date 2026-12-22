---
type: test
path: "website/test/Site/ViewTest.pudu"
fidelity: Active
tags: [test, website, view]
aliases: [ViewTest, View Tests]
---

# ViewTest

## Purpose

Checks the views that take text from a reader or from the build: the explorer, the suggestions, the not-found page, the marked text of a result, the shell's slot, and the tiers of a unit's overview.

Uses [[website/test/Site/Rules]] and checks [[website/src/Site/View/Explorer]], [[website/src/Site/View/Parts]], [[website/src/Site/View/Shell]], [[website/src/Site/View/Suggest]], and [[website/src/Site/View/Unit]].

## Cases

- **Escaping.** A hostile string typed into the explorer, the dialog's answer, the not-found page, and a marked name is shown as text. No `img` element is written, and the escaped form is present. A dialog with no matches shows no list.
- **Marking.** A marked text shows each match in a `mark` element, and escapes what is around it. A text with no words is shown as it is.
- **Suggestions.** Options are numbered from zero. An option says what its match is and where, such as `Function in Kit.Tensor`. The last option leads to every match with the typed words in its address. The list has the listbox role.
- **Words from an address.** The last name of an address is searched for, without its extension. An address with no name gives no words.
- **Shell.** A page with the slot is accepted. A page without it, or with two, is refused. The Worker's source holds the same slot text.
- **Frame.** The frame holds at least four named icon buttons.
- **Unit.** A module belongs to the tier of its folder, and the overview lists it under that folder's name. A unit overview has no rank wording.

## Invariants

- The slot text in the Worker's source is read from `edge/worker.mjs`, so a change to either copy fails the test.

## Grill Log

- **Q:** Why check the slot text against the host file and not only against itself?
  **A:** The Worker finds the slot by its text alone. If the two texts differ, every shell would be served with no result. _Rationale:_ a test that reads both sources fails at build time, before a visitor sees the gap. _Rejected:_ checking only the copy in `Shell`. **Status:** RESOLVED

- **Q:** Why is the escaping tested in the explorer and in the dialog's answer?
  **A:** Both echo request text back to the reader. _Rationale:_ the other views take their text from the catalogue and from `units.toml`, which are build inputs. _Rejected:_ a generic escaping test that covers views with no request input. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/edge]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Parts]]
- [[website/src/Site/View/Shell]]
- [[website/src/Site/View/Suggest]]
- [[website/src/Site/View/Unit]]
- [[website/test/Site/Rules]]
