---
type: module
path: "@root/src/Kit/Random/Sources/Stream.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, random, sources, deterministic]
aliases: [Stream, splitmix-stream]
---

# Stream

> `@Kit.Random.Sources.Stream`: a seeded SplitMix64 stream, the same seed yielding the same values on every platform and release.

## Purpose

Supplies the random source for initialization and dropout masks. The algorithm is fixed by this package, not borrowed from the standard library, so a recorded seed reproduces a run across language releases. A stream is a value: every draw answers the next stream alongside the drawn value.

## Interface

### Signatures

```pudu
export type Stream = { state: UInt64 }
export type Drawn[T] = Threaded[Stream, T]

export fn seeded(seed: Int) -> Stream
export fn nextBits(stream: &Stream) -> (Stream, UInt64)
export fn uniform(stream: &Stream) -> (Stream, Float64)
export fn between(stream: &Stream, low: Float64, high: Float64) -> (Stream, Float64)
export fn normal(stream: &Stream) -> (Stream, Float64)
export fn below(stream: &Stream, bound: Int) -> (Stream, Int)
export fn many(stream: &Stream, count: Int, draw: Projection[Stream, (Stream, Float64)]) -> (Stream, Array[Float64])
export fn fork(stream: &Stream, lane: Int) -> Stream
```

### Governance

- The constants `GAMMA`, `MIX_A`, and `MIX_B` are the SplitMix64 values. Changing any of them changes every recorded seed.
- Results are reproducible: the same seed and the same sequence of calls yield the same values.
- Streams are values. Copying a stream forks an identical sequence; the parent is not advanced by a copy.

### Linkage

- **Requires:** `Std.Math.Float` (the standard float module, imported as `F`), [[Callback]] (`Projection` alias for the `many` draw), [[Error]] (`Threaded`).
- **Consumed by:** none inside the audited set. Initializers and dropout masks are outside this set.

## Algorithm

1. `seeded(seed)`: when the seed converts to unsigned 64-bit, use it as the state. Otherwise use the binary64 bit pattern of the seed.
2. `nextBits(stream)`:
   1. `state` becomes the previous state plus `GAMMA`, with wrapping addition.
   2. `a` becomes `(state xor state >> 30)` times `MIX_A`, wrapping.
   3. `b` becomes `(a xor a >> 27)` times `MIX_B`, wrapping.
   4. The output is `b xor b >> 31`. The next stream carries `state`.
3. `uniform(stream)`: take the 64-bit output, shift right by eleven to keep the top 53 bits, convert, and multiply by `UNIT` (two to the minus 53). The result lies in `[0, 1)`.
4. `between(low, high)`: `low + (high - low) * uniform`.
5. `normal`: two uniforms; the Box–Muller transform gives `sqrt(-2 ln(1 - u1)) * cos(tau * u2)`. A failed logarithm yields zero.
6. `below(bound)`: a non-positive bound returns zero and the unchanged stream. Otherwise scale a uniform by the bound, floor it, and clamp to `bound - 1`.
7. `many(count, draw)`: thread the stream through `draw` `count` times and collect the values.
8. `fork(lane)`: mix the lane through a fresh SplitMix64 step, then xor the result into the parent state. The parent is not advanced, so forking does not change the parent's sequence.

## Negative Logic (Prohibited Paths)

- Do NOT substitute the standard library's random source. It is not reproducible across releases.
- Do NOT use the low bits of the output for a uniform value. Only the top 53 bits are used.
- Do NOT advance a parent stream to derive a child. Use `fork`.
- Do NOT reuse a stream value after drawing from it. Thread the returned stream onward.
- Do NOT draw from a stream shared between parallel lanes. Give each lane its own fork.

## Edge Cases

- `below(stream, 0)` and negative bounds return `0` with the stream unchanged.
- `uniform` never returns exactly one; the top-53-bit construction stops below it.
- `normal` cannot receive a non-positive logarithm argument because `u1` lies in `[0, 1)`; the zero fallback is a guard, not a reachable path.
- A negative `seeded` argument that does not convert to unsigned 64-bit takes the binary64 bit pattern, so distinct negative seeds map to distinct states but not through integer bits.
- Two forks with the same lane from the same parent state are identical; different lanes from one parent differ.

## Depth

DEPTH DEEP. Eight operations over one value type, with the reproducibility contract in the constants. Deletion test: removing the module leaves initialization and masks depending on a source whose sequence can change with the toolchain.

## Grill Log

- **Q:** Why SplitMix64 rather than the standard source?
  **A:** SplitMix64, fixed by this package. _Rationale:_ a recorded seed must reproduce an initialization or a dropout mask across language releases, so the algorithm belongs to the package. _Rejected:_ the standard library source, whose sequence is not contracted across releases. **RESOLVED**
- **Q:** Which bits make a uniform value?
  **A:** The top 53 bits of the output, scaled by two to the minus 53. _Rationale:_ 53 bits fill the binary64 significand exactly, so every representable step in `[0, 1)` is reachable and none is biased. _Rejected:_ the full 64 bits, which lose precision on conversion, and low bits, which have weaker statistical properties. **RESOLVED**
- **Q:** How are forked streams made independent?
  **A:** Each child is the parent state xor a mixed lane value, and the parent is left unchanged. _Rationale:_ parallel work needs distinct sequences without disturbing the parent's order. _Rejected:_ advancing the parent to derive children, which makes results depend on how many forks were taken. **RESOLVED**
- **Q:** Is `between` allowed to exceed `high`?
  **A:** Its contract is `[low, high)`. _Rationale:_ with `uniform` below one, the sum stays below `high` up to binary64 rounding of the scale. _Rejected:_ a closed upper bound, which would require an extra draw. **RESOLVED**

## Variants

- Rejected: a mutable generator that updates in place. A value stream makes the reproducibility of each call explicit in the type and avoids hidden aliasing between parallel lanes.

## Referenced by

- [[src/Kit/Random/Sources/Sampling]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
- [[src/Kit/Classical/_MOC]]
