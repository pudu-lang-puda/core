---
type: module
path: "@root/src/Kit/Autograd/Check/Profiler.pudu"
unit: autograd
tier: Check
source: src/Kit/Autograd/Check/Profiler.pudu
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, check, profiler, trace, memory, prehook]
aliases: [Profiler]
---

# `Kit.Autograd.Check.Profiler`

> `@Kit.Autograd.Check.Profiler`: pure value-oriented execution and memory profiling records, event aggregation, trace event JSON serialization, custom function metadata descriptors, and autograd node pre-hook registration.

## Purpose

Provides portable, side-effect-free profiling data structures and aggregation helpers in the `Check` tier of `Kit.Autograd`: timing intervals (`Interval`), device kernel descriptors (`Kernel`), recorded execution events (`FunctionEvent`, `EventList`), grouped and overall summaries (`FunctionEventAvg`, `keyAverages`, `totalAverage`, `selfCpuTimeTotal`), memory allocation accumulators (`MemRecordsAcc`), string interning (`StringTable`), uniqueness enforcement (`EnforceUnique`), custom autograd function metadata descriptors (`BackwardFunction`, `InplaceFunction`, `NestedIOFunction`, `VariableMeta`), trace event JSON export (`exportChromeTrace`), and named pre-hook registration on autograd node identifiers (`PrehookEntry`, `PrehookTable`, `registerPrehook`).

## Interface

### Exports

- Profiling types: `Interval`, `Kernel`, `FunctionEvent`, `FunctionEventAvg`, `EventList`, `MemRecordsAcc`, `StringTable`, `EnforceUnique`
- Autograd metadata types: `BackwardFunction`, `InplaceFunction`, `NestedIOFunction`, `VariableMeta`
- Pre-hook types: `PrehookEntry`, `PrehookTable`
- Functions: `recordFunction`, `keyAverages`, `totalAverage`, `selfCpuTimeTotal`, `exportChromeTrace`, `registerPrehook`, `recordMemory`, `internString`, `checkUnique`

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`.

## Negative Logic (Prohibited Paths)

- `recordFunction` refuses empty event names, inverted intervals (`endUs < startUs`), negative `cpuTimeUs` or `deviceTimeUs`, and non-positive `count` with `InvalidArgument`.
- `registerPrehook` refuses negative `nodeId` with `OutOfBounds`, empty `hookName` with `InvalidArgument`, and duplicate `(nodeId, hookName)` registrations with `InvalidArgument`.
- `recordMemory` refuses negative `timestampUs` with `InvalidArgument`.
- `checkUnique` refuses empty keys and previously seen keys with `InvalidArgument`.

## Grill Log

- **Q:** How should self CPU time be computed when profiling events overlap or nest?
  **A:** For each event `j`, find its immediate enclosing parent event `p` (the enclosing event with the smallest interval span, breaking equal-span ties by earlier index `p < j`), subtract direct children's `cpuTimeUs` from their parent's `cpuTimeUs`, and clamp at `0`. _Rationale:_ prevents double-counting nested spans while staying exact for flat sequential traces and pure over immutable `EventList` values. **RESOLVED**
- **Q:** How should `exportChromeTrace` serialize trace events without hand-rolled string escaping?
  **A:** Project each `FunctionEvent` into an internal `TraceEventEntry` record (`name`, `ph = "X"`, `ts`, `dur`, `pid`, `tid`, `args`) inside a `TraceDocument{traceEvents}` wrapper deriving `Encode`, and serialize via `Std.Json.encode`. _Rationale:_ guarantees valid trace event JSON with proper string escaping for arbitrary operation names. **RESOLVED**
- **Q:** How should `registerPrehook` store hooks in a pure value-oriented module?
  **A:** Maintain an immutable `PrehookTable` holding `Array[PrehookEntry]` (`nodeId`, `hookName`), validating non-negative `nodeId`, non-empty `hookName`, and uniqueness per `(nodeId, hookName)` before returning the updated table. _Rationale:_ avoids hidden global state and makes hook registration deterministic and testable. **RESOLVED**

## Referenced by

- [[src/Kit/Autograd/_MOC]]
