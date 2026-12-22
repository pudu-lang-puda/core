---
type: module
path: "@root/src/Kit/Apps/Retrieval/VectorStore.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, apps, retrieval, embeddings]
---

# VectorStore

> `@Kit.Apps.Retrieval.VectorStore`: dense vector index with Cosine, DotProduct, and L2 similarity search dispatched via const table.

### Governance

- Norms and cosine similarity read `Elementary.sqrt`, so an undefined element gives an undefined norm or similarity.

## Grill Log
- **Q:** How does `L2Distance` rank hits alongside `Cosine` and `DotProduct`?
  **A:** Returns negated Euclidean distance so higher score always means better match across all three metrics. _Rationale:_ uniform descending sort. _Rejected:_ metric-dependent sort directions. **RESOLVED**

## Referenced by
[[src/Kit/Apps/Pipelines/Runner]] · [[test/Kit/InteropAppsTest]]
