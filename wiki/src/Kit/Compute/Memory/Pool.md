---
type: module
path: "@root/src/Kit/Compute/Memory/Pool.pudu"
fidelity: Active
subsystem: "[[Execution abstractions]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, compute, memory, pool, streams]
aliases: [Pool, MemoryPool, Streams]
---

# Pool

> `@Kit.Compute.Memory.Pool`: page-aligned bucketed device buffer cache, fragmentation metrics, and stream synchronization events.

## Purpose

Provides reusable page-aligned buffer allocation with pressure limits, cache reuse tracking, fragmentation measurement, and monotonic event signaling/waiting across execution streams.

## Interface

### Signatures

```pudu
export type PoolConfig = { pageBytes: Int, limitBytes: Int } derives Show, Ord, Encode, Decode
export type Block = { id: Int, requestedBytes: Int, alignedBytes: Int, inUse: Bool } derives Show, Ord, Encode, Decode
export type SyncEvent = { id: Int, streamId: Int, sequence: Int, signaled: Bool } derives Show, Ord, Encode, Decode
export type MemoryPool = { config: PoolConfig, nextId: Int, blocks: Array[Block], activeBytes: Int, cachedBytes: Int, peakBytes: Int, cacheHits: Int, allocations: Int, events: Map[Int, SyncEvent] } derives Show, Ord, Encode, Decode

export fn create(config: PoolConfig) -> Result[MemoryPool, KitError]
export fn allocate(pool: &MemoryPool, bytes: Int) -> Result[(MemoryPool, Int), KitError]
export fn release(pool: &MemoryPool, blockId: Int) -> Result[MemoryPool, KitError]
export fn trim(pool: &MemoryPool) -> MemoryPool
export fn fragmentation(pool: &MemoryPool) -> Float64
export fn signalEvent(pool: &MemoryPool, eventId: Int, streamId: Int, sequence: Int) -> MemoryPool
export fn isSignaled(pool: &MemoryPool, eventId: Int) -> Bool
```

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Validation.Provider`, `Kit.Core.Validation.Rules`, `PuduLangValidator`.
- **Consumed by:** `Kit.Metal.Backend.Metal`, `test/Kit/ComputeTest`.

## Algorithm

- Aligns requested bytes up to `config.pageBytes` (default 16384 for Apple Silicon).
- Searches cached free blocks for the smallest fit; reuses it (`cacheHits + 1`) or allocates a fresh block if `activeBytes + cachedBytes + aligned <= limitBytes`.
- On pressure, automatically trims free cache before failing with `ResourceExhausted`.

## Negative Logic (Prohibited Paths)

- Never allocate beyond `config.limitBytes`; return `ResourceExhausted`.

## Depth

DEPTH DEEP. Full caching allocator and stream event table in pure immutable state.

## Grill Log

- **Q:** What happens when a new allocation exceeds `limitBytes` while cached free blocks are sitting idle?
  **A:** Evict free blocks first (`trim`) and retry before returning `ResourceExhausted`. _Rationale:_ prevents false OOMs under cache reuse. _Rejected:_ failing immediately without eviction. **RESOLVED**

## Referenced by

[[src/Kit/Compute/_MOC]] · [[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]
