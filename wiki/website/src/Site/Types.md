---
type: module
path: "website/src/Site/Types.pudu"
fidelity: Active
subsystem: "[[website/_MOC]]"
tags: [module, website, types]
aliases: [Types, Site types]
---

# Types

## Purpose

The record shapes that more than one module of the site is built from, and the templates the closed kinds and the paged answers are built on.

Depends on `Std.Types` (`Merge`). Imported by [[website/src/Site/Brand/Mark]], [[website/src/Site/Catalog/Filter]], [[website/src/Site/Catalog/Kind]], [[website/src/Site/Blog/Post]], [[website/src/Site/Seo]], [[website/src/Site/View/Article]], [[website/src/Site/View/Layout]], [[website/src/Site/View/Parts]], and the publisher.

## Exports

- `type Link = { label, href }`: a named address.
- `template Table[Kind, Facts] { Map[Kind, Facts] }`: the factory table a closed kind looks its facts up in.
- `template Paged[Item] { { entries: Array[Item], total: Int, page: Int, pages: Int } }`: one page of a longer list, with the size of the whole.
- `template Answered[Item, Notes] { Merge[Paged[Item], Notes] }`: a page of answers with what else the search has to say about them.

## Grill Log

- **Q:** Why build the types on `Std.Types` and not define them in each module?
  **A:** Several modules need the same link shape and the same paging shape. _Rationale:_ one definition keeps the search, the blog, and the publisher equal. _Rejected:_ a copy in each module. **Status:** RESOLVED

- **Q:** Why a template for the factory table and not one table per kind?
  **A:** The closed kinds in the site have the same lookup. _Rationale:_ one template gives one shape to check. _Rejected:_ a separate table type for each kind. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/src/Site/Blog/Post]]
- [[website/src/Site/Brand/Mark]]
- [[website/src/Site/Catalog/Filter]]
- [[website/src/Site/Catalog/Kind]]
- [[website/src/Site/Publish/Contents]]
- [[website/src/Site/Publish/Documents]]
- [[website/src/Site/Seo]]
- [[website/src/Site/View/Article]]
- [[website/src/Site/View/Blog]]
- [[website/src/Site/View/Layout]]
- [[website/src/Site/View/Parts]]
