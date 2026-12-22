---
type: test
path: "@root/test/Kit/ReplicaTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, distributed, replicas, data-parallel, gradients]
---

# ReplicaTest

Qualification suite for the replicated training step. Replicas over uneven parts of a batch must find the loss, gradients, and running statistics that one model finds over the whole batch, the worker count must change nothing, replicas must draw their own dropout, and counts that cannot run must be refused. The file holds one suite, `Replica`, with one test case, "replicas equal one model". That case passes when a `Rules` schema of six rules accepts the collected facts.

## Principle

The model is a two-layer network with a Gelu activation between its linear layers, mapping three features to two. The batch has seven rows, split into three replicas of sizes three, two, and two. Values are sine ramps, so the run repeats exactly.

Values match when they differ by less than `1e-12`. The whole-batch reference runs one model over all seven rows with a fixed seed.

## Measurements

| Field | Measured |
| ----- | -------- |
| `sameLoss` | The loss of three uneven replicas equals the whole-batch loss. |
| `sameGradients` | Every averaged gradient equals the whole-batch gradient. |
| `sameUnderThreads` | Three workers and one worker give exactly equal loss and gradients. |
| `buffersAveraged` | Running statistics of a batch norm over two replicas equal the row-weighted mean of the column sums, and no trainable parameter changes. |
| `drawsDiffer` | A replica of one row and a replica of two equal rows, both with dropout, give different losses. |
| `accepted` | Zero replicas, more replicas than rows, and zero workers are refused. |

## Rules

The rules are built by `Rules.schema` over the `ReplicaFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `sameLoss` | `sameLoss` | Uneven parts answer the loss of the whole batch. |
| `sameGradients` | `sameGradients` | Uneven parts answer the gradients of the whole batch. |
| `sameUnderThreads` | `sameUnderThreads` | The number of workers changes nothing. |
| `buffersAveraged` | `buffersAveraged` | Running statistics are the mean over replicas, weighed by rows. |
| `drawsDiffer` | `drawsDiffer` | Replicas draw their own dropout. |
| `accepted` | `accepted` | Counts that cannot run are refused. |

## Diagnostic

Each failed rule is reported by the rule's message: uneven parts that disagree with the whole batch, a worker count that changes the answer, or a refused count that was accepted. A failure of the measurement reports the message of the error.

## Scope

- The step is in [[src/Kit/Distributed/Parallel/Replicas]], and the shards it uses come from [[src/Kit/Tensor/Compose/Join]].
- The batch and the loss contract are in [[src/Kit/Data/Loader/Dataset]] and [[src/Kit/Training/Engine/Trainer]].
- Gradients come from [[src/Kit/Autograd/Engine/Backward]], and the streams from [[src/Kit/Random/Sources/Stream]].

## Grill Log

- **Q:** Why use uneven parts, rather than equal halves?
  **A:** Equal halves would hide a mistake that weighs parts equally. Seven rows over three replicas gives sizes that differ, so only a row-weighted merge matches the whole batch. _Rationale:_ the claim is that the step answers the batch mean for uneven parts. **RESOLVED**
- **Q:** Why compare the thread counts for exact equality rather than a tolerance?
  **A:** The worker count is claimed to change nothing, so any difference at all is a fault. _Rationale:_ the check uses exact equality of loss and gradient stores. **RESOLVED**
- **Q:** Why is dropout used to test that replicas draw apart?
  **A:** Dropout reads the random stream of the pass, so the loss changes when a replica's stream changes. Two equal rows as one replica and one row each as two replicas then give different losses. _Rationale:_ the claim is that each replica has its own stream. **RESOLVED**
- **Q:** Why does the batch norm check compare running means rather than the loss?
  **A:** Running statistics are the buffers the step must average, and the loss does not show them. _Rationale:_ the claim covers buffers as well as the loss and gradients. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Distributed/Parallel/Replicas]]
