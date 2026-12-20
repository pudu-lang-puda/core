---
type: module
path: "@root/src/Kit/Apps/Pipelines/Runner.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, apps, pipelines, rag]
---

# Runner

> `@Kit.Apps.Pipelines.Runner`: end-to-end text-generation and retrieval-augmented generation (RAG) pipelines.

## Grill Log
- **Q:** How does `ragAnswer` combine retrieved context with the query?
  **A:** Concatenates top-K hit texts with the query string, encodes via `Tokenizer`, generates with KV-cached `Generator`, and decodes to text. _Rationale:_ pure native end-to-end RAG. _Rejected:_ external pipeline glue. **RESOLVED**

## Referenced by
[[test/Kit/InteropAppsTest]]
