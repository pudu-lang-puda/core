---
type: module
path: "website/src/Site/Catalog/Words.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, catalog, search]
aliases: [Words, Spelling correction]
---

# Words

## Purpose

The words a name is made of, and the known word a misspelled one stands for. [[website/src/Site/Catalog/Entry]], [[website/src/Site/Catalog/Filter]], and [[website/src/Site/Catalog/Store]] use it.

Depends on the standard library only.

## Exports

- `of(name: Str) -> Array[Str]`: the lowered words of a name. Names part at punctuation and at case changes: `batchedMatmul` holds two words, `Kit.KVCache` holds three, `MAX_ELEMENTS` holds two, and `Conv2d` holds one.
- `nearest(word: Str, vocabulary: &Array[Str]) -> Str`: the known word closest to `word`, or `word` itself when none is close enough.

## Behaviour

- A part starts at a capital that follows a small letter or a digit, and at the last capital of a run that a small letter follows.
- The number of slips a word may hold depends on its length: none under 4 characters, one from 4 to 7, and two from 8 characters. A slip is an added, dropped, or replaced letter, or two neighbouring letters swapped.
- The first letter has to be the same as the known word's. A candidate must be at least as long as the word less its allowance.
- A slip count is the fewest slips that turn the word into the start of the known word, so a known word can also be a longer one whose start matches.
- Between two candidates, the one with fewer slips wins. Then the one nearer in length. Then the earlier one in `vocabulary`, which lists the more frequent words first.

## Invariants

- A word too short to have a slip allowance is returned unchanged.
- The vocabulary is read as given. [[website/src/Site/Catalog/Store]] writes it most frequent first.

## Grill Log

- **Q:** Why limit the slips by word length?
  **A:** A short word matches too many words at one slip. _Rationale:_ a four-letter word at two slips matches almost any other word of its length. _Rejected:_ one slip for every length. **Status:** RESOLVED

- **Q:** Why keep the first letter fixed?
  **A:** Most typing errors keep the first letter, and the rule removes many false matches. _Rationale:_ it cuts the candidates without a table of errors. _Rejected:_ a full phonetic match. **Status:** RESOLVED

- **Q:** Why is the nearer length considered before frequency?
  **A:** Between two words with the same slip count, the one of nearly the same length is the likelier intent. _Rationale:_ frequency breaks what is still tied. _Rejected:_ frequency first, which would prefer a long common word over the closer one. **Status:** RESOLVED

- **Q:** Why does frequency break the last tie and not the alphabet?
  **A:** The more common word is the likelier intent. _Rationale:_ the frequency comes from the catalogue, so it needs no extra data. _Rejected:_ the first word in alphabetical order. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Store]]
- [[website/test/Site/CatalogTest]]
