---
type: module
path: "@root/src/Kit/Data/Loader/Sampler.pudu"
fidelity: Active
subsystem: "[[Data]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, data, loader, sampler, batching]
aliases: [Sampler, Kit.Data.Loader.Sampler]
---

# Sampler

> `@Kit.Data.Loader.Sampler`: which rows a pass visits, in which order, and in which batches.

## Purpose

A sampler answers row numbers and never reads the rows, so samplers combine: draw an order, take the share of one replica, then cut it into batches. Every draw threads a `Stream` and answers the next stream with its result. Uneven division is an explicit choice: `Repeat` fills the short shares from the start, and `Drop` leaves the remainder out.

## Interface

### Signatures

```pudu
export type Uneven = Repeat | Drop

export fn shuffled(count: Int, stream: &Stream) -> (Stream, Array[Int])
export fn weighted(weights: &Array[Float64], count: Int, repeats: Bool, stream: &Stream) -> Drawn[Array[Int]]
export fn balanced(labels: &Array[Int], count: Int, stream: &Stream) -> Drawn[Array[Int]]
export fn stratified(labels: &Array[Int], stream: &Stream) -> (Stream, Array[Int])
export fn share(order: &Array[Int], replica: Int, replicas: Int, uneven: Uneven) -> Fallible[Array[Int]]
export fn batched(order: &Array[Int], size: Int, dropLast: Bool) -> Fallible[Array[Array[Int]]]
export fn byLength(lengths: &Array[Int], size: Int, stream: &Stream) -> Drawn[Array[Array[Int]]]
```

### Governance

- `shuffled` gives every row once, in random order.
- `weighted` refuses a weight that is negative or not finite, a negative count, and, without repeats, a count above the number of rows with positive weight. A refusal is `InvalidArgument`.
- `balanced` draws with repeats so that each class of `labels` is equally likely.
- `stratified` visits every row once and spreads each class evenly over the pass, so that batches keep the proportions of the whole.
- `share` refuses a replica outside `[0, replicas)`. Every share has one size: `Repeat` rounds up, `Drop` rounds down.
- `batched` refuses a batch size below one. With `dropLast` a short final batch is removed.
- `byLength` groups rows of similar length, longest first, and visits the batches in random order.

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Kit.Random.Sources.Stream` (`Drawn`, `Stream`, and the draws).
- **Consumed by:** [[src/Kit/Data/Loader/Dataset]], [[src/Kit/Data/Pipeline/Augment]], [[test/Kit/DataFeedTest]].

## Grill Log

- **Q:** Why does `share` take the replica and the replica count rather than a slice of the order?
  **A:** Each replica reads its rows by stride from one shared order, so every replica has the same size and no row is copied. _Rationale:_ the share is a function of the order, which keeps replicas on the same pass. _Rejected:_ cutting the order into contiguous slices, which skews uneven passes. **RESOLVED**
- **Q:** Why is `Uneven` explicit instead of a default?
  **A:** A short share changes the number of rows a pass sees, so the choice belongs to the caller. _Rationale:_ a validator never supplies a default. _Rejected:_ silent repetition. **RESOLVED**

## Referenced by

- [[src/Kit/Data/_MOC]]
- [[src/Kit/Data/Loader/Dataset]]
- [[src/Kit/Data/Pipeline/Augment]]
- [[test/Kit/DataFeedTest]]
