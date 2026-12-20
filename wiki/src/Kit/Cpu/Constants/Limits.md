---
type: module
path: "@root/src/Kit/Cpu/Constants/Limits.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_score: 0.3
depth_status: SHALLOW
coupling: 0.0
interface_stability: 0.98
tags: [module, shallow, cpu, constants]
aliases: [Limits, Kit.Cpu.Constants.Limits]
---

# Limits

> /** @Kit.Cpu.Constants.Limits: the host backend's lane width, worker bounds, and rule codes */

## Purpose

Named constants for the host backend: the native lane width, the lower and upper worker bounds, and the rule code reported when a worker count falls outside them. Every value that the [[src/Kit/Cpu/Config/Options|options]] and the [[src/Kit/Cpu/Backend/Cpu|CPU backend]] depend on is defined here and nowhere else.

## Interface

### Signatures

```pudu
const LANE_WIDTH: Int = 2
const MIN_WORKERS: Int = 1
const MAX_WORKERS: Int = 256
const WORKERS_OUT_OF_RANGE: Str = "AI0301"
```

### Governance

- Values are compile-time constants. No value is read from the environment or the host.
- The rule code is the only source of `AI0301` in the package. Other units refer to it by this name.
- Changing `MAX_WORKERS` or `WORKERS_OUT_OF_RANGE` changes a public contract and requires a walk of `## Referenced by`.

### Linkage

- **Requires:** none.
- **Consumed by:** [[src/Kit/Cpu/Config/Options|Options]], [[src/Kit/Cpu/Backend/Cpu|Cpu backend]].

## Algorithm

1. `LANE_WIDTH` is reported as the `vector` field of the CPU capability. Its value matches the binary64 lane count of the reference target.
2. `MIN_WORKERS` is the smallest accepted worker count; the single-worker default is built from it.
3. `MAX_WORKERS` is the upper bound of the inclusive range `MIN_WORKERS` to `MAX_WORKERS`.
4. `WORKERS_OUT_OF_RANGE` is the code attached to the worker rule when the range check fails.

## Negative Logic (Prohibited Paths)

- Do NOT inline these literals in other units. Reference the constant.
- Do NOT derive `LANE_WIDTH` from the running host. The capability report must be the same on every build of the reference target.
- Do NOT add rule codes here that no validator uses.

## Edge Cases

- `MIN_WORKERS` and `MAX_WORKERS` are both accepted values; only values beyond them fail.

## Depth

DEPTH 0.30 (SHALLOW). A constants home with no behaviour. It is kept as its own unit on purpose: the named-constants policy keeps codes and bounds in one module so that a change is visible in one diff.

## Grill Log

- **Q:** Should `LANE_WIDTH` be detected at runtime? **[RESOLVED]**
  **A:** No. It is a constant for the reference target. _Rationale:_ the capability report must not vary between hosts that build the same release. _Rejected:_ runtime detection (report changes per machine, dispatch becomes host dependent).
- **Q:** Why is the lower worker bound one? **[RESOLVED]**
  **A:** One worker runs on every host, so it is the bound every backend can honour. _Rejected:_ zero workers (no executor can run kernels).
- **Q:** Why cap workers at 256? **[RESOLVED]**
  **A:** It bounds parallel fan-out so that a configuration cannot request an unbounded thread count. _Rejected:_ no upper bound (a single option could exhaust the host).
- **Q:** Where do the rule codes live? **[RESOLVED]**
  **A:** Here, as documented constants. _Rationale:_ codes are named once and referred to by name. _Rejected:_ inline string literals in the validator (codes drift from their uses).

## Variants

Rejected shapes:

- Per-host lane detection: nondeterministic capability report.
- Codes spelled inline in each validator: duplicated literals.

## Referenced by

[[src/Kit/Cpu/_MOC|Cpu]] · [[src/Kit/Cpu/Config/Options|Options]] · [[src/Kit/Cpu/Backend/Cpu|Cpu backend]]
