---
type: module
unit: nn
tier: Modules
source: src/Kit/Nn/Modules/Hooks.pudu
---

# `Kit.Nn.Modules.Hooks`

Functional, immutable module lifecycle hook registries, parametrization evaluation caching, base module type introspection, and pruning removal helpers.

## Purpose

Provides pure, value-oriented registration and removal of module lifecycle hooks across forward, backward, and registration phases without global mutable state. Also provides pass-scoped parametrization tensor caching (`ParametrizationCache` / `cached`), base module name recovery (`typeBeforeParametrizations`), and pruning removal (`remove`) delegating to `Kit.Nn.State.Parametrize.removePruning`.

## Exports

- **Hook kinds & handles:** `HookKind`, `HookKindInfo`, `ALL_HOOK_KINDS`, `hookKindInfo`, `hookKindName`, `HookHandle`, `HookEntry`
- **Hook callback aliases & contexts:** `ForwardHookContext`, `BackwardHookContext`, `ForwardPreHook`, `ForwardHook`, `BackwardHook`, `FullBackwardPreHook`, `FullBackwardHook`, `BufferRegistrationHook`, `ParameterRegistrationHook`, `ModuleRegistrationHook`
- **Registry & registration:** `ModuleHookRegistry`, `emptyRegistry`, `hookCount`, `registerModuleForwardPreHook`, `registerModuleForwardHook`, `registerModuleBackwardHook`, `registerModuleFullBackwardPreHook`, `registerModuleFullBackwardHook`, `registerModuleBufferRegistrationHook`, `registerModuleParameterRegistrationHook`, `registerModuleModuleRegistrationHook`, `removeHook`
- **Parametrization & pruning helpers:** `ParametrizationCache`, `emptyCache`, `cached`, `typeBeforeParametrizations`, `remove`

## Governance

- Every closed `HookKind` variant dispatches through `const` factory tables (`HOOK_KINDS` and `HOOK_REMOVERS`) with zero per-call match ladders.
- All hook callback signatures use `Kit.Core.Functions.Callback` aliases (`BiMapper`, `TryMapper`, `TryBiMapper`); no inline `fn(...)` types appear in signatures, fields, or tables.
- Registration functions are pure and immutable: each allocates a monotonic `HookHandle{id, kind}` and returns `(updatedRegistry, handle)`.
- `removeHook` removes the entry matching `handle.id` from the list selected by `handle.kind` via `HOOK_REMOVERS`, leaving all other hooks and registration order intact.
- `cached` memoizes evaluated `ParametrizationList` chains in `ParametrizationCache.entries` when `cache.active` is `true`, and evaluates without memoizing when `cache.active` is `false`.
- `typeBeforeParametrizations` strips a leading `"Parametrized"` or `"parametrized."` wrapper prefix from `target.name` when a non-empty base name follows, otherwise returns `target.name` unchanged.
- `remove` delegates directly to `Kit.Nn.State.Parametrize.removePruning` to permanently apply and strip `_orig`/`_mask` entries from a `Store`.

## Grill Log

- **Q:** Why keep module hooks in an immutable `ModuleHookRegistry` value instead of mutating a global table?
  **A:** `Kit.Nn` threads all execution state explicitly through values (like `Pass` and `Store`). An immutable registry returning `(ModuleHookRegistry, HookHandle)` preserves determinism, thread-safety, and composability across tests and training loops. **RESOLVED**
- **Q:** Why dispatch `removeHook` through a `const` remover table keyed by `HookKind` instead of a `match` chain?
  **A:** Repository governance requires every closed `Kind` sum type to dispatch through a `const` factory table keyed by the enum, avoiding per-call match ladders and keeping `HookKind` metadata and removal logic declarative. **RESOLVED**
- **Q:** How does `ParametrizationCache` avoid re-evaluating a parametrization chain multiple times during one forward pass?
  **A:** Callers thread a `ParametrizationCache` through a pass and call `cached(&cache, name, &list)`. On the first lookup while `cache.active` is `true`, the transform chain runs once from `list.original` and stores the resulting tensor under `name`; subsequent lookups return the cached tensor directly. **RESOLVED**
- **Q:** Why does `remove` delegate to `Parametrize.removePruning` instead of manipulating `Store` keys directly?
  **A:** `Kit.Nn.State.Parametrize` owns the `_orig`/`_mask` storage invariant and mask application logic; delegating keeps a single source of truth across the `State` and `Modules` tiers. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/Modules/Module]]
- [[src/Kit/Nn/State/Parametrize]]
