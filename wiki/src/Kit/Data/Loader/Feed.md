---
type: module
path: "@root/src/Kit/Data/Loader/Feed.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, loader, threads, feed]
aliases: [Feed, Kit.Data.Loader.Feed]
---

# Feed

> `@Kit.Data.Loader.Feed`: batches prepared on threads while the consumer folds them in order.

## Purpose

Worker `w` of `n` prepares batches `w`, `w + n`, `w + 2n`, and so on, into a bounded channel of its own. The consumer reads the channels in turn, so batches arrive in order and at most `workers * (held + 1)` batches exist ahead of it. Each row draws from a stream forked from the feed seed and the row's place in the pass, so the number of workers never changes what arrives.

## Interface

### Signatures

```pudu
export type Prepare = fn(&Stream, Sample) -> Fallible[Sample]
export type Consume[S] = TryBiMapper[S, Batch, S, KitError]
export type Feed = { dataset: Dataset, batches: Array[Array[Int]], prepare: Prepare, collate: Collate, workers: Int, held: Int, seed: Int }

export fn unchanged(_stream: &Stream, sample: Sample) -> Fallible[Sample]
export fn fold[S](feed: &Feed, seed: S, consume: Consume[S]) -> Fallible[S]
```

### Governance

- `fold` refuses a feed with fewer than one worker or less room than one batch, with `InvalidArgument`.
- `fold` stops at the first failure on either side: a failed preparation ends its worker, and a failed fold ends the pass.
- A worker that cannot start is reported as `ResourceExhausted`.
- A lane that ends before its batch arrives is reported as `UnsupportedOperation`.

### Linkage

- **Requires:** [[src/Kit/Data/Loader/Collate]], [[src/Kit/Data/Loader/Dataset]], `Kit.Random.Sources.Stream`, `Kit.Core.Functions.Callback`, `Std.Channel`, `Std.Concurrent`.
- **Consumed by:** [[test/Kit/DataFeedTest]].

## Grill Log

- **Q:** Why does each worker own its own channel rather than sharing one?
  **A:** Batch `at` always comes from lane `at % workers`, so the consumer reads in order without sorting. _Rationale:_ order is fixed by construction, not by timing. _Rejected:_ one shared channel with reordering. **RESOLVED**
- **Q:** Why fork a stream per row from its place in the pass?
  **A:** A row's random change then depends only on its position, not on which worker prepared it. _Rationale:_ worker count does not change results. _Rejected:_ one stream per worker. **RESOLVED**

## Referenced by

- [[src/Kit/Data/_MOC]]
- [[test/Kit/DataFeedTest]]
