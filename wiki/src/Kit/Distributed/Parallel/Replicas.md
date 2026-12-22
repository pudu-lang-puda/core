---
type: module
path: "@root/src/Kit/Distributed/Parallel/Replicas.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, data-parallel, replicas, training]
aliases: [Replicas, Kit.Distributed.Parallel.Replicas]
---

# Replicas

> `@Kit.Distributed.Parallel.Replicas`: one training step of a model replicated over the parts of a batch.

## Purpose

Runs one training step with the batch split into parts, one part per replica. Every replica reads the same parameters, takes its own rows and its own random stream, and records its own graph. The losses, gradients, and running statistics of the replicas are then averaged, with each replica weighed by its number of rows. For a loss that is a mean over rows, the averaged result equals the result of one model over the whole batch. Replicas run on bounded threads, and the number of workers does not change the answer.

## Interface

### Signatures

```pudu
export type Replication = { replicas: Int, workers: Int, seed: Int }
export type ReplicaStep = { loss: Float64, gradients: Store, store: Store }

export fn shard(batch: &Batch, parts: Int) -> Fallible[Array[Batch]]
export fn step(model: &Module, store: &Store, batch: &Batch, lossFn: LossFn, replication: &Replication) -> Fallible[ReplicaStep]
```

### Governance

- `shard` splits a batch into `parts` runs of rows. The sizes differ by at most one, and the earlier parts take the extra rows. A part count below one, or above the number of rows, is refused with `InvalidArgument`.
- `step` refuses a worker count below one with `InvalidArgument`. It shards the batch into `replication.replicas` parts, and runs each part as one replica.
- Each replica forks its random stream from `Stream.seeded(seed)`, using its own part index as the lane. Replicas therefore draw their own random values.
- Each replica runs the model in training mode, and its loss must be one number. A loss that is not one number is refused with `ShapeMismatch`.
- The loss of the step is the mean of the replica losses, each weighed by its rows. Each gradient is the same weighted mean, taken for every trainable parameter.
- Running statistics are averaged in the same way, and each averaged statistic is frozen in the returned store, so the optimizer never updates it.
- A replica that does not finish is refused with `ResourceExhausted`.
- `ReplicaStep` holds the averaged loss, the averaged gradients, and the given store with averaged running statistics.

### Linkage

- **Requires:** [[Concurrent]], [[Float]], [[Backward]], [[Tape]], [[Error]], [[Batch]] (`Data.Loader.Dataset`), [[Module]], [[Store]], [[Stream]], [[Join]], [[Tensor]], [[Trainer]] (`LossFn`, `LossInput`).
- **Consumed by:** the test [[test/Kit/ReplicaTest]].

## Algorithm

1. `step` refuses a worker count below one, then calls `shard`.
2. Each shard becomes a `Part` with its lane index. The parts run through `Concurrent.mapResultBounded` with the worker count as the bound.
3. `replica` binds the store, records the features and labels as constants, starts a training pass with the forked stream, runs the model, and scores the prediction with the loss function.
4. `replica` runs the backward pass from the loss and collects the gradients of the trainable parameters.
5. `merge` computes each replica's share as its rows over the total rows. It sums the weighted losses and blends each gradient and each running statistic with those shares.
6. `merge` upserts each averaged running statistic into the store, then freezes it.

## Negative Logic (Prohibited Paths)

- Do NOT share one random stream between replicas. Each replica forks its own lane.
- Do NOT average the replicas without weights by rows. Unweighted averages do not match the batch for uneven parts.
- Do NOT let a replica own a parameter. Parameters are read from the given store, and only buffers are returned as averaged values.
- Do NOT accept a replica count above the row count. Such a part would have no rows.

## Edge Cases

- Parts with one row each, with uneven sizes, are weighed by their own rows.
- The answer does not depend on the worker count. The test compares three workers with one worker over three replicas.
- Zero replicas, a batch with fewer rows than replicas, and zero workers are refused before any replica runs.
- A model with no running statistics returns the given store unchanged.

## Depth

DEPTH DEEP. Sharding, the replica pass, the row weighting, the gradient and buffer blending, and the frozen buffers live here. Deletion test: a caller that spreads a batch by hand would repeat the row weights, the lane forks, and the buffer freezing, and could get the batch mean wrong for uneven parts.

## Grill Log

- **Q:** Why weigh each replica by its number of rows? **A:** For a loss that is a mean over rows, the mean over the whole batch equals the row-weighted mean of the replica means. _Rationale:_ the test checks the replicas against one model over the same seven rows, split into uneven parts. **RESOLVED**
- **Q:** Why does each replica fork its own random stream? **A:** The fork uses the part's lane, so replicas draw different random values. _Rationale:_ the test checks that two halves of a batch with dropout give a different loss from one half. **RESOLVED**
- **Q:** Why does the number of workers not change the answer? **A:** The test compares the threaded step with the single-worker step for exact equality of loss and gradients. _Rationale:_ the module doc states that the worker count never changes the answer. **RESOLVED**

## Referenced by

[[test/Kit/ReplicaTest]]
