---
type: module
path: "@root/src/Kit/Data/Loader/Dataset.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, dataset, dataloader, preprocessing]
---

# Dataset

> `@Kit.Data.Loader.Dataset`: index-view datasets, seeded Fisher-Yates shuffle, train/val split, batch collation, and image preprocessing.

## Interface
- `Sample`, `Dataset`, `Batch`.
- `fromSamples`, `length`, `get`, `shuffle`, `split`, `take`, `skip`, `batches`, `normalizeImage`, `horizontalFlip`.

## Grill Log
- **Q:** How do `shuffle`, `split`, `take`, and `skip` avoid copying underlying sample tensors?
  **A:** `Dataset` keeps `samples` immutable and transforms only the lightweight `indices: Array[Int]` view table. _Rationale:_ O(N) integer swaps instead of tensor copies. _Rejected:_ copying tensor arrays on every epoch shuffle. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[test/Kit/DataTokenizersTest]]
