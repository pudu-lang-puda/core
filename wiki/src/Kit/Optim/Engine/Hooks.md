---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/Hooks.pudu
---

# `Kit.Optim.Engine.Hooks`

Functional, immutable optimizer lifecycle hook registry supporting pre- and post-hooks around optimizer steps, state-dictionary export, and state-dictionary loading. Closed hook kinds (`OptimHookKind`) dispatch metadata, counting, and removal through `const` factory tables.

## Exports

- `OptimHookKind`, `OptimHookKindInfo`, `OPTIM_HOOK_KINDS`, `hookKindInfo`
- `OptimHookHandle`, `OptimizerHookRegistry`, `emptyHooks`, `hookCount`
- `StepContext`, `StateDictPreContext`, `LoadStateDictPreContext`, `LoadStateDictPostContext`
- `StepHook`, `StepCallback`, `StateDictPreHook`, `StateDictPostHook`, `StateDictCallback`, `LoadStateDictPreHook`, `LoadStateDictPostHook`, `LoadStateDictCallback`
- `registerStepPreHook`, `registerStepPostHook`, `registerStateDictPreHook`, `registerStateDictPostHook`, `registerLoadStateDictPreHook`, `registerLoadStateDictPostHook`, `removeOptimHook`
- `runStepHooks`, `runStateDictHooks`, `runLoadStateDictHooks`

## Grill Log

- **Q**: Why does `OptimizerHookRegistry` store six typed arrays instead of a single heterogeneously typed map?
  **A**: Each lifecycle point carries a distinct payload (`StepContext`, `StateDictPreContext`, `OptimizerStateDict`, `LoadStateDictPreContext`, `LoadStateDictPostContext`). Dedicated typed arrays preserve compile-time type safety and FIFO registration order without dynamic casts, while `OptimHookHandle` and `const` dispatch tables (`KIND_INFOS`, `REMOVERS`, `COUNTERS`) unify kind-indexed operations.
- **Q**: Why does every registration function return `(OptimizerHookRegistry, OptimHookHandle)` instead of mutating in place?
  **A**: Optimizer workflows in `Kit.Optim` are pure and immutable. Returning the next registry alongside a monotonically assigned `OptimHookHandle` lets callers thread registries safely across steps and detach individual hooks via `removeOptimHook` without side effects.
- **Q**: What happens if `removeOptimHook` is called twice with the same handle or with an unknown handle ID?
  **A**: Removal filters by handle ID on the targeted kind's array, making repeated or unknown removals idempotent no-ops that return an unchanged registry.
- **Q**: How does `runStepHooks` propagate hook failures?
  **A**: Pre-hooks, the step callback, and post-hooks all return `Result[..., KitError]` and compose with `?`, so any error short-circuits immediately and prevents subsequent hooks or the step from running on invalid state.

## Referenced by

- [[src/Kit/Optim/README]]
