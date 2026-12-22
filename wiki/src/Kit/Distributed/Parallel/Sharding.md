---
type: module
path: "@root/src/Kit/Distributed/Parallel/Sharding.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, tensor-parallel, pipeline-parallel, data-parallel]
---

# Sharding

> `@Kit.Distributed.Parallel.Sharding`: data-parallel gradient averaging, ColumnParallelLinear, RowParallelLinear, and 1F1B pipeline schedules.

## Algorithm

### `schedule1F1B(numStages, numMicroBatches)`

```pudu
export fn schedule1F1B(numStages: Int, numMicroBatches: Int) -> Result[Array[PipelineStep], KitError]
```

- Simulates one step per stage per clock tick. Each stage runs a backward step as soon as one is ready, otherwise a forward step.
- Stage `s` never holds more than `numStages - s` forward activations that wait for their backward step.
- Forward `m` on stage `s` needs forward `m` on stage `s-1`. Backward `m` on stage `s` needs backward `m` on stage `s+1`, and on the last stage it needs its own forward `m`.
- Fewer than one stage or one micro-batch is refused with `InvalidArgument`.

## Grill Log
- **Q:** Does `rowParallelLinear(columnParallelLinear(x, W1), W2)` match dense `(x @ W1) @ W2`?
  **A:** Yes, to machine precision (`< 1e-12`), verifying sharded TP MLP parity with a single AllReduce. _Rationale:_ exact mathematical equivalence. _Rejected:_ approximate sharding. **RESOLVED**
- **Q:** Why bound the forward steps in the 1F1B schedule?
  **A:** Without the bound, the first stage runs every forward step before its first backward step, so its memory grows with the number of micro-batches. The bound caps the waiting activations at `numStages - s` per stage. _Rationale:_ activation memory stays fixed as micro-batches grow. _Rejected:_ all forwards first, then all backwards. **RESOLVED**

## Referenced by
[[test/Kit/PeftDistributedTest]] · [[test/Kit/PipelineScheduleTest]]
