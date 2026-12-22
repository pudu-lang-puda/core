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
- `Sample`, `Dataset`, `Batch`, `StreamingDataset`.
- `fromSamples`, `concat`, `pick`, `length`, `get`, `shuffle`, `filter`, `split`, `take`, `batches`, `batchesForEpoch`, `streamFrom`, `streamNext`, `normalizeImage`, `horizontalFlip`.
- `concat` joins datasets in order and shares their samples. `pick` answers the visible rows named by an order, which may repeat, and refuses a row outside the dataset with `OutOfBounds`.
- `shuffle` draws its order from `Kit.Data.Loader.Sampler.shuffled`.

## Grill Log
- **Q:** How do `shuffle`, `split`, `take`, and `batchesForEpoch` avoid copying underlying sample tensors and prevent empty splits or repeated epoch shuffles?
  **A:** `Dataset` keeps `samples` immutable and transforms only `indices: Array[Int]`; `split` clamps the cut to `[1, n - 1]` when `n >= 2`; `batchesForEpoch` mixes `epoch` into the shuffle seed so each epoch produces a distinct permutation. _Rationale:_ O(N) integer swaps with non-empty splits and epoch-varying shuffle order. _Rejected:_ copying tensor arrays or reusing epoch-0 shuffle order. **RESOLVED**

- **Q:** What happens to a NaN setting that reaches a range check on this page?
  **A:** It is refused. The changed checks are negated comparisons such as `!(std[ch] > 0.0)`, which is true for NaN, so the call fails instead of passing a NaN value on. Checks changed on this page: `!(std[ch] > 0.0)`. **RESOLVED**

## Referenced by
[[src/Kit/Data/_MOC]] · [[src/Kit/Data/Loader/Sampler]] · [[test/Kit/DataTokenizersTest]] · [[test/Kit/IssueRegressionTest]] · [[test/Kit/DataFeedTest]]
