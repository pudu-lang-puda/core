---
type: module
path: "website/src/Site/Assets.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, assets, performance]
aliases: [Assets, Asset Bundle]
---

# Assets

## Purpose

Joins and names the stylesheet and the script, computes the allowance the content policy gives the inline theme script, and carries the addresses a page loads. The files themselves are described on [[website/assets]].

Depends on the standard library only. [[website/src/Site/View/Layout]], [[website/src/Site/View/Blog]], and [[website/programs/Publish]] use it.

## Exports

- `type Bundle = { style: Str, script: Str, theme: Str, version: Str, search: Array[Str] }`: the stylesheet and script addresses, the inline theme script, the digest of the public files, and the three addresses the search dialog loads: its worker, the program, and the catalogue, in that order.
- `nameOf(text: Str) -> Str`: the first 12 hex characters of the SHA-256 of `text`.
- `versioned(path: Str, version: Str) -> Str`: `path` followed by `?v=` and the version.
- `compact(css: Str) -> Str`: removes `/* */` comments, trims each line, and drops empty lines. It keeps the order of rules and of values.
- `style(sheets: &Array[Str], version: Str) -> Str`: joins the sheets in order, compacts them, replaces `{{version}}` with the version, and ends the text with a newline.
- `allowance(script: Str) -> Str`: `'sha256-'` followed by the base64 of the script's SHA-256, in single quotes. Empty text when the digest cannot be decoded.

## Invariants

- The name of a file is a function of its text. A changed text gets a new name.
- The allowance is computed from the exact text that [[website/src/Site/View/Layout]] writes inline.
- Names made here have one length, 12 characters. The search program, the catalogue, and the search worker are named with SHA3-256 instead, in [[website/programs/Publish]].

## Grill Log

- **Q:** Why are names tied to the content?
  **A:** A cached copy of a changed file would stay in use for a year without a new name. _Rationale:_ the name is the version, so the cache can be immutable and still correct. _Rejected:_ a version number typed by hand. **Status:** RESOLVED

- **Q:** Why compute the allowance here?
  **A:** The content policy needs the hash the browser computes from the inline text. _Rationale:_ one function computes it from the text, so the two cannot differ. _Rejected:_ a hash written in the policy by hand. **Status:** RESOLVED

- **Q:** Why does compaction keep the rule order?
  **A:** Later rules can override earlier ones, and reordering would change how pages look. _Rationale:_ the output must look the same as the source. _Rejected:_ sorting rules to make the file smaller. **Status:** RESOLVED

- **Q:** Why does the bundle carry the search addresses?
  **A:** The dialog's loader needs three addresses, and the layout writes them into one data attribute. _Rationale:_ the script receives its addresses from the page and does not guess file names. _Rejected:_ fixed paths in the script. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/assets]]
- [[website/programs/Publish]]
- [[website/src/Site/Constants]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Layout]]
- [[website/test/Site/PublishTest]]
