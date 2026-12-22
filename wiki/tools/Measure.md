---
type: tool
path: "@root/tools/Measure.pudu"
fidelity: Active
subsystem: "[[Benchmarks]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [tool, benchmark, performance, measurements]
---

# Measure

> `@Tools.Measure`: The median time of nine everyday float32 kernels, run once by the interpreter and once built with `--native`, for the table on the measurements page.

## Behaviour

- Builds each workload's inputs once from seeded normal streams: vectors of 4,096 values, a 64 by 64 matrix, and the product operands of sizes 64, 128, 256, 512, and `[4, 576] x [576, 1536]`.
- Each workload is a named call with a repeat count. A sample runs the call that many times, and the time per call is the elapsed time divided by the repeat count.
- Takes 16 samples per workload and discards the first, which warms the caches. The reported figure is the middle of the remaining 15 after sorting.
- Prints one line per workload with its name and the median in milliseconds, four decimals.
- Exits with 0 on success, and with 1 and the error message on a failed call.

The workloads and repeat counts are fixed in the source: 100 repeats for the elementwise operations, 20 for `exp`, the 64 by 64 softmax, and the 64 by 64 product, 5 for 128 by 128, 2 for 256 by 256 and the feed-forward product, and 1 for 512 by 512.

## Grill Log

- **Q:** Why run the same program in both modes?
  **A:** The two columns of the measurements table are read side by side, so the inputs, the workloads, and the sample counts must be identical. _Rationale:_ a difference between the columns then comes from the build mode and not from the program. _Rejected:_ a separate interpreted benchmark, whose workloads could drift from the native one. **Status:** RESOLVED

- **Q:** Why the median of 15 samples?
  **A:** A median is stable against one slow sample from another process on the machine, and 15 samples give a middle value without an even-count average. _Rationale:_ the table reports one figure per cell that a reader can repeat. _Rejected:_ the mean, which a single slow sample moves, and the minimum, which favours the fastest moment of a run. **Status:** RESOLVED

- **Q:** Why repeat each call inside a sample?
  **A:** A single call of a 4,096-element add takes microseconds, which is close to the resolution of the clock. _Rationale:_ each sample must be long against the clock, so the repeat count is chosen per workload. _Rejected:_ one call per sample, whose times would be dominated by timer noise. **Status:** RESOLVED

## Referenced by

- [[tools/_MOC]]
