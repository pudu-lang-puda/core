---
type: module
unit: nn
tier: Modules
source: src/Kit/Nn/Modules/Hooks.pudu
---

# `Kit.Nn.Modules.Hooks`

Module hooks as values: forward and gradient hooks that attach to exactly one module, registration hooks for parameters and buffers, and removal by handle. Also parametrization evaluation caching, base module name recovery, and pruning removal helpers.

## Purpose

A `ModuleHookRegistry` holds hooks per kind as an immutable value. `hooked` answers a new module with the same name and parameters whose step runs the forward hooks, so a hook attaches to one module and the pass carries no registry. Gradient hooks run inside the backward walk and change the gradient that flows through the module. Registration hooks run before a parameter or buffer is inserted.

## Interface

### Signatures

```pudu
export type HookKind = | ForwardPre | Forward | FullBackwardPre | FullBackward | BufferRegistration | ParameterRegistration derives Show, Ord, Encode, Decode
export type HookKindInfo = { name: Str, phase: Str } derives Show, Ord, Encode, Decode
export type HookHandle = { id: Int, kind: HookKind } derives Show, Ord, Encode, Decode
export type HookEntry[H] = { id: Int, hook: H }
export type ForwardPreHookContext = { target: Module, pass: Pass, input: Var }
export type ForwardHookContext = { target: Module, pass: Pass, input: Var, output: Var }
export type GradientHookContext = { target: Module, tape: Tape, grad: Var }
export type ForwardPreHook = Attempt[ForwardPreHookContext, (Pass, Var)]
export type ForwardHook = Attempt[ForwardHookContext, (Pass, Var)]
export type FullBackwardPreHook = Attempt[GradientHookContext, (Tape, Var)]
export type FullBackwardHook = Attempt[GradientHookContext, (Tape, Var)]
export type BufferRegistrationHook = AttemptWith[Str, Tensor]
export type ParameterRegistrationHook = AttemptWith[Str, Tensor]
export type ModuleHookRegistry = {
  nextId: Int,
  forwardPre: Array[HookEntry[ForwardPreHook]],
  forward: Array[HookEntry[ForwardHook]],
  fullBackwardPre: Array[HookEntry[FullBackwardPreHook]],
  fullBackward: Array[HookEntry[FullBackwardHook]],
  bufferRegistration: Array[HookEntry[BufferRegistrationHook]],
  parameterRegistration: Array[HookEntry[ParameterRegistrationHook]]
}
export type ParametrizationCache = { active: Bool, entries: Map[Str, Tensor] }

export const ALL_HOOK_KINDS: Array[HookKind]

export fn hookKindInfo(kind: HookKind) -> HookKindInfo
export fn hookKindName(kind: HookKind) -> Str
export fn emptyRegistry() -> ModuleHookRegistry
export fn hookCount(registry: &ModuleHookRegistry) -> Int
export fn registerModuleForwardPreHook(registry: &ModuleHookRegistry, hook: ForwardPreHook) -> (ModuleHookRegistry, HookHandle)
export fn registerModuleForwardHook(registry: &ModuleHookRegistry, hook: ForwardHook) -> (ModuleHookRegistry, HookHandle)
export fn registerModuleFullBackwardPreHook(registry: &ModuleHookRegistry, hook: FullBackwardPreHook) -> (ModuleHookRegistry, HookHandle)
export fn registerModuleFullBackwardHook(registry: &ModuleHookRegistry, hook: FullBackwardHook) -> (ModuleHookRegistry, HookHandle)
export fn registerModuleBufferRegistrationHook(registry: &ModuleHookRegistry, hook: BufferRegistrationHook) -> (ModuleHookRegistry, HookHandle)
export fn registerModuleParameterRegistrationHook(registry: &ModuleHookRegistry, hook: ParameterRegistrationHook) -> (ModuleHookRegistry, HookHandle)
export fn removeHook(registry: &ModuleHookRegistry, handle: &HookHandle) -> ModuleHookRegistry
export fn hooked(registry: &ModuleHookRegistry, target: &Module) -> Module
export fn registerParameter(registry: &ModuleHookRegistry, target: &Module, name: Str, tensor: &Tensor) -> Fallible[Module]
export fn registerBuffer(registry: &ModuleHookRegistry, target: &Module, name: Str, tensor: &Tensor) -> Fallible[Module]
export fn emptyCache() -> ParametrizationCache
export fn cached(cache: &ParametrizationCache, name: Str, list: &ParametrizationList) -> Fallible[(ParametrizationCache, Tensor)]
export fn typeBeforeParametrizations(target: &Module) -> Str
export fn remove(store: &Store, name: Str) -> Fallible[Store]
```

### Governance

- Each `HookKind` dispatches through a `const` factory table keyed by the enum; no match chain re-derives a kind's facts per call.
- Gradient hooks are the full backward pre and full backward kinds only, with no separate child or module-level backward kind. A module has one input and one output, so one input-gradient hook is enough, and children are closed over by a composed step, so nothing can register a child hook later.
- Hooks run in registration order, each seeing the previous answer. A refusal from any hook stops the step with its error.
- `hooked(registry, target)` answers a module with the same name and parameters. Its step runs the forward pre hooks on the input, then the module, then the forward hooks on the output. The registry is not read by `Modules.run`.
- `registerParameter` and `registerBuffer` run their hooks on the name and tensor, then insert the tensor. A buffer is frozen.
- Gradient hooks run inside the backward walk through identity `Custom` nodes around the module. Full backward pre hooks see the output gradient before the module is differentiated. Full backward hooks see this module's own contribution to its input gradient.
- A gradient hook cannot run where no gradient flows, so an untracked input means its hooks do not run.
- A hook that changes a gradient's shape is refused with `ShapeMismatch`.
- Hooks thread the pass or tape they receive, so their work is recorded and second derivatives stay right.
- `removeHook` removes the entry matching `handle.id` from the list selected by `handle.kind`, leaving all other hooks and their order intact.

### Parametrization and pruning helpers

- `ParametrizationCache` holds `active` and `entries`. `cached` memoizes evaluated `ParametrizationList` chains in `entries` when `cache.active` is `true`, and evaluates without memoizing when it is `false`.
- `typeBeforeParametrizations` strips a leading `"Parametrized"` or `"parametrized."` wrapper prefix from `target.name` when a non-empty base name follows, otherwise returns `target.name` unchanged.
- `remove` delegates directly to `Kit.Nn.State.Parametrize.removePruning` to permanently apply and strip `_orig`/`_mask` entries from a `Store`.

## Grill Log

- **Q:** Why keep module hooks in an immutable `ModuleHookRegistry` value instead of mutating a global table? **A:** `Kit.Nn` threads all execution state explicitly through values (like `Pass` and `Store`). An immutable registry returning `(ModuleHookRegistry, HookHandle)` preserves determinism, thread-safety, and composability across tests and training loops. **RESOLVED**
- **Q:** Why does `hooked` build a module instead of `Modules.run` reading a registry? **A:** The registry then needs no slot in `Pass`, and hooks attach to exactly one module. _Rejected:_ a registry field on `Pass` that every module reads. **RESOLVED**
- **Q:** Why is there no backward hook kind and no module registration hook kind? **A:** A module has one input and one output, so one input-gradient hook covers the gradient the module contributes. Children are closed over by a composed step, so a hook on a child could not be registered after the composition. _Rejected:_ separate backward and child registration kinds that would duplicate the full backward hooks. **RESOLVED**
- **Q:** Why run gradient hooks through identity `Custom` nodes? **A:** The backward walk only runs a hook where a gradient flows through a recorded node, so the node is the place where a hook can see and change the gradient. _Rejected:_ calling hooks outside the walk, which would miss second derivatives. **RESOLVED**
- **Q:** Why dispatch `removeHook` through a `const` remover table keyed by `HookKind` instead of a `match` chain? **A:** Repository governance requires every closed `Kind` sum type to dispatch through a `const` factory table keyed by the enum, avoiding per-call match ladders and keeping `HookKind` metadata and removal logic declarative. **RESOLVED**
- **Q:** How does `ParametrizationCache` avoid re-evaluating a parametrization chain multiple times during one forward pass? **A:** Callers thread a `ParametrizationCache` through a pass and call `cached(&cache, name, &list)`. On the first lookup while `cache.active` is `true`, the transform chain runs once from `list.original` and stores the resulting tensor under `name`; subsequent lookups return the cached tensor directly. **RESOLVED**
- **Q:** Why does `remove` delegate to `Parametrize.removePruning` instead of manipulating `Store` keys directly? **A:** `Kit.Nn.State.Parametrize` owns the `_orig`/`_mask` storage invariant and mask application logic; delegating keeps a single source of truth across the `State` and `Modules` tiers. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/Modules/Module]]
- [[src/Kit/Nn/State/Parametrize]]
- [[test/Kit/ModuleHooksTest]]
