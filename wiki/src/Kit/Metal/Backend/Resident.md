---
type: module
unit: compute-metal
tier: Backend
module: Kit.Metal.Backend.Resident
tags: [module, metal, decode, attention, residency]
---

# Kit.Metal.Backend.Resident

Decoding steps over device-resident half-precision buffers: row copies into a key and value cache, bias, rotary positions, causal grouped-query attention, and the greedy token choice. One token needs one wait.

## Interface

```pudu
/** @Kit.Metal.Backend.Resident.AttentionPlan — how a pass reads its key and value caches
 *
 * @field heads    query heads
 * @field kvHeads  key and value heads, a divisor of `heads`
 * @field kvLen    rows of the caches that hold keys and values
 * @field pastLen  rows held before the first query row
 */
export type AttentionPlan = { heads: Int, kvHeads: Int, kvLen: Int, pastLen: Int } derives Show, Ord, Encode, Decode
/// Copies `count` whole rows of `source` from `sourceRow` into `target` at `targetRow`.
export fn copyRows(ctx: &MetalContext, source: &DeviceBuffer, sourceRow: Int, target: &DeviceBuffer, targetRow: Int, count: Int) -> Fallible[()]
/// Records `out = input + bias`, with the `[1, cols]` bias added to every row.
export fn addBias(ctx: &MetalContext, input: &DeviceBuffer, bias: &DeviceBuffer, out: &DeviceBuffer) -> Fallible[()]
/// Records the rotary positions `startPos`, `startPos + 1`, ... on the rows of `[seqLen, heads * headDim]`.
export fn rotate(ctx: &MetalContext, input: &DeviceBuffer, out: &DeviceBuffer, heads: Int, startPos: Int, theta: Float64) -> Fallible[()]
/// Records causal grouped-query attention over the first `plan.kvLen` rows of the key and value caches.
export fn attend(ctx: &MetalContext, queries: &DeviceBuffer, keys: &DeviceBuffer, values: &DeviceBuffer, out: &DeviceBuffer, plan: AttentionPlan) -> Fallible[()]
/// Submits the recorded work, then answers the first largest column of `row`.
export fn argmaxRow(ctx: &MetalContext, buffer: &DeviceBuffer, row: Int) -> Fallible[Int]
```

## Contract

- `copyRows`, `addBias`, `rotate`, and `attend` join the open batch of `ctx` and return without a host wait. `argmaxRow` submits the recorded work and waits for it.
- `copyRows` moves whole rows, so a key and value cache is written in place and earlier rows are not copied again.
- `rotate` pairs element i with i + headDim / 2 in each head. An odd head width is refused with `InvalidArgument`. The head widths the suite checks are 6 and 64, and an odd width of 1 is refused.
- `attend` reads only the first `plan.kvLen` rows of each cache. Query row i sees keys 0 to `plan.pastLen + i`. A `kvLen` past the capacity of the cache is refused with `InvalidArgument`, and so are heads that do not group into `kvHeads`.
- A cache narrower than `kvHeads * headDim` is refused with `ShapeMismatch`. A bias of another width than the input is refused with `ShapeMismatch`.
- A row range outside its buffer is refused with `InvalidArgument`, for `copyRows` as well as `argmaxRow`.
- A full-precision buffer given to `rotate` is refused with `InvalidArgument`.
- `argmaxRow` returns the lowest column index among equal maxima.
- An answer written over its own key or value cache is refused with `InvalidArgument`.
- `attend` takes head widths up to 256, and `copyRows` needs buffers of equal width and precision.
- `addBias` and `attend` refuse full-precision buffers with `InvalidArgument`.

## Grill Log

- **Q:** Why a cache with fixed capacity written in place?
  **A:** Joining caches copies every earlier key for every token, so the cost of a step grows with the context length. A fixed capacity buffer takes one row per token and reads only the first `kvLen` rows. _Rejected:_ joined caches. **RESOLVED**
- **Q:** Why are keys split across SIMD groups?
  **A:** Each group keeps a running softmax over its share of the keys, and the groups are merged at the end. Each key is scored once per head. _Rejected:_ scoring every key again for each output element, which repeats the work `headDim` times. **RESOLVED**
- **Q:** Why separate this module from `Context`?
  **A:** `Context` owns memory and batches. This module owns decoding steps. Both stay below 500 lines. **RESOLVED**

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Context]]
- [[test/Kit/DeviceDecodeTest]]
