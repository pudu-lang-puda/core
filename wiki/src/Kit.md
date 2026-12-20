---
type: module
path: "@root/src/Kit.pudu"
fidelity: Active
subsystem: "[[Entry]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit|Ai entry]]"
depth_score: 0.35
depth_status: SHALLOW
coupling: 3.0
interface_stability: 0.95
tags: [module, entry, shallow]
aliases: [Ai, Ai entry]
---

# Ai entry

> /** @Kit.Entry: the package entry, the release, the default runtime, and its capability report */

## Purpose

The package entry point. It names the release, builds the default runtime that holds the host CPU backend, and reports what every backend of that runtime declares. Consumers that want a single call for the default setup start here. No operation logic lives in this unit.

## Interface

### Signatures

```pudu
fn version() -> Str

fn runtime() -> Runtime

fn capabilities() -> Array[Capability]
```

### Governance

- The default runtime uses the `Refuse` fallback. It never guesses a backend.
- The default runtime registers exactly one backend: the single-worker host CPU backend.
- `version` reports the constant from the core version unit; it is not computed here.

### Linkage

- **Requires:** [[src/Kit/Compute/Dispatch/Runtime|Runtime]] (`empty`, `register`, `capabilities`, `Refuse`), [[src/Kit/Compute/Contracts/Backend|Backend contract]] (`Capability`), [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] (`host`), [[src/Kit/Core/Constants/Version|Version]].
- **Consumed by:** [[test/Kit/TensorTest|TensorTest]] (dispatch checks), external consumers of the package.

## Algorithm

1. `version()` returns the release constant from the version unit.
2. `runtime()` builds an empty runtime with the `Refuse` policy, then registers `Cpu.host()`.
3. `capabilities()` builds the default runtime and returns the capability of each registered backend in order.

## Negative Logic (Prohibited Paths)

- Do NOT change the default fallback to `AnyCapable` here.
- Do NOT register a backend that is not listed in the Linkage section of this page.
- Do NOT compute the version string in this unit.
- Do NOT add operation functions to this entry; operations are reached through the runtime unit.

## Edge Cases

- `capabilities()` on the default runtime returns one element, the CPU capability.
- Each call to `runtime()` builds a new value; nothing is cached.

## Depth

DEPTH 0.35 (SHALLOW). Three functions that compose existing units. It is deliberately thin so that the default setup is visible in one place.
Deletion test: removing it forces each consumer to repeat the default registration and its fallback choice.

## Grill Log

- **Q:** Should the default runtime use `AnyCapable`? **[RESOLVED]**
  **A:** No. `Refuse` is the default for the whole package. _Rationale:_ a guessed backend hides a missing capability. _Rejected:_ `AnyCapable` as default.
- **Q:** Should `runtime()` be cached? **[RESOLVED]**
  **A:** No. The value is small and building it is cheap; caching adds shared state. _Rejected:_ a module-level cached runtime.
- **Q:** Should the entry expose operations directly? **[RESOLVED]**
  **A:** No. Operations live in the runtime unit so the entry stays a composition point. _Rejected:_ re-exporting every operation (duplicates the runtime surface).

## Variants

Rejected shapes:

- A configurable default runtime with arguments: the defaults are the contract, so consumers build their own runtime when they need other backends.

## Referenced by

[[src/Kit/Compute/Dispatch/Runtime|Runtime]] · [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] · [[test/Kit/TensorTest|TensorTest]] · [[src/_MOC|Src]]
