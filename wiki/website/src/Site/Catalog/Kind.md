---
type: module
path: "website/src/Site/Catalog/Kind.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, catalog]
aliases: [Kind, Catalogue kinds]
---

# Kind

## Purpose

The closed set of things the catalogue lists, with the facts each kind shows as. A blog post is a kind, so the explorer filters posts and guides the same way.

Depends on [[website/src/Site/Types]] for the `Table` template. [[website/src/Site/Catalog/Filter]], [[website/src/Site/Catalog/Entry]], [[website/src/Site/View/Parts]], [[website/src/Site/View/Layout]], [[website/src/Site/View/Explorer]], [[website/src/Site/View/Suggest]], and [[website/programs/Publish]] use it.

## Exports

- `type DeclKind = Module | Function | Constant | Record | Union | Alias | Opaque | Trait | Guide | Article derives Show, Ord`.
- `type KindInfo = { key, label, plural, mark }`: `mark` is the letter that a kind's tile shows.
- `ALL_KINDS: Array[DeclKind]`: the ten kinds in the order the explorer's facets show them.
- `info(kind: DeclKind) -> KindInfo`: the facts of a kind.
- `parse(key: Str) -> Option[DeclKind]`: the kind a stable key names.
- `named(key: Str) -> KindInfo`: the facts a stable key stands for. A key no kind has is shown as itself, with an empty `mark`.

| Kind | Key | Label | Plural | Mark |
| --- | --- | --- | --- | --- |
| Module | `module` | Module | Modules | M |
| Function | `function` | Function | Functions | ƒ |
| Record | `record` | Record | Records | R |
| Union | `union` | Union | Unions | U |
| Alias | `alias` | Alias | Aliases | A |
| Opaque | `opaque` | Opaque type | Opaque types | O |
| Trait | `trait` | Trait | Traits | T |
| Constant | `constant` | Constant | Constants | C |
| Guide | `guide` | Guide | Guides | G |
| Article | `article` | Blog post | Blog posts | B |

## Invariants

- The facts are in a `const` table keyed by the enum. `info` reads that table. `BY_KEY` is built once from `info`, so `parse` is one lookup.
- Every kind has a key, and each key parses back to its kind.
- An unknown key gives no kind. [[website/programs/Publish]] refuses a catalogue entry whose kind it does not know, so `named`'s fallback is never shown on a built site.

## Grill Log

- **Q:** Why a table keyed by the enum and not a match?
  **A:** The facts are prebuilt and the lookup is one step. _Rationale:_ the rule for closed kinds in the repository is a factory table. _Rejected:_ a match that builds the facts on each call. **Status:** RESOLVED

- **Q:** Why is a blog post a kind?
  **A:** The explorer filters by kind, and posts must be found the same way as guides. _Rationale:_ one filter covers declarations, guides, and posts. _Rejected:_ a separate search for posts. **Status:** RESOLVED

- **Q:** Why does `named` fall back to the key?
  **A:** A key the table does not hold is shown as written rather than as nothing. _Rationale:_ the publisher refuses such entries, so the fallback is only ever a display of an unknown key. _Rejected:_ an empty label. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/programs/Publish]]
- [[website/src/Site/Catalog/Entry]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Types]]
- [[website/src/Site/View/Explorer]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
- [[website/src/Site/View/Suggest]]
- [[website/test/Site/CatalogTest]]
