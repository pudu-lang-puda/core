---
type: module
path: "@root/src/Kit/Nn/Modules/Module.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, modules, kit]
aliases: [Kit, Kit.Nn.Modules.Module]
---

# Kit

> `@Kit.Nn.Modules.Module`: the module contract: a named parameter store and one forward step over a threaded pass.

## Purpose

Owns the shape every neural module shares. A module is a record with a local name, its local parameter store, and a step function from a `Call` (pass plus input variable) to the next pass and output variable. A pass threads the tape, bound parameters, current parameter prefix, settings, random stream, and pending buffer updates, so a forward pass has no hidden mutable state and composition is ordinary function composition.

## Interface

### Signatures

```pudu
export type Settings = { training: Bool, dtype: DType }
export type Update = { name: Str, tensor: Tensor }
export type Pass = { tape: Tape, bound: Bound, prefix: Str, settings: Settings, stream: Stream, updates: Array[Update], visible: Option[Tensor] }
export type Passed[T] = Threaded[Pass, T]
export type Call = { pass: Pass, input: Var }
export type Step = Mapper[Call, Passed[Var]]
export type Module = { name: Str, params: Store, step: Step }

export const TRAINING: Settings
export const EVALUATION: Settings
export fn empty(name: Str) -> Module
export fn build(name: Str, params: Store, step: Step) -> Module
export fn scoped(prefix: &Str, name: Str) -> Str
export fn begin(tape: &Tape, bound: &Bound, settings: Settings, stream: Stream) -> Pass
export fn withTape(pass: &Pass, nextTape: Tape) -> Pass
export fn withVisible(pass: &Pass, visible: Option[Tensor]) -> Pass
export fn run(target: &Module, pass: &Pass, input: &Var) -> Passed[Var]
export fn forward(target: &Module, tape: &Tape, bound: &Bound, settings: Settings, seed: Int, input: &Var) -> Passed[Var]
export fn evaluate(target: &Module, tape: &Tape, bound: &Bound, input: &Var) -> Passed[Var]
export fn commit(pass: &Pass, store: &Store) -> Fallible[Store]
export fn assemble(target: &Module) -> Store
export fn parameters(target: &Module) -> Int
export fn freeze(target: &Module, store: &Store) -> Fallible[Store]
export fn unfreeze(target: &Module, store: &Store) -> Fallible[Store]
```

### Governance

- `visible` is a bool `[batch, time]` mask of the sequence steps that exist, or `None` when every step exists. `begin` sets it to `None`. `withVisible` replaces it, and sequence modules such as attention read it from the pass they receive.
- `scoped(prefix, name)` appends `name` and a dot to the prefix; the root prefix is empty, so a root module named `mlp` owns parameters under `mlp.`.
- `run` scopes the pass prefix by `target.name` through `scoped` and calls `target.step`; the returned pass restores the caller's prefix so siblings each scope from the same parent. A leaf reads a parameter with `pass.prefix + localName`.
- `forward` builds a pass at the root prefix with a seeded stream and runs the module; `evaluate` does the same with evaluation settings and stream seed zero.
- `commit` upserts every pending buffer update into the store and freezes each updated name, so buffers are excluded from optimizers.
- `assemble` prefixes `target.params` by the root module name through `assembleStore`, preserving frozen flags; a refused assembly answers an empty store. `freeze` and `unfreeze` set the frozen flag on every assembled name, refusing an unknown name.
- `Step` is a `Mapper` from `Call`, reusing the shared callback alias; no inline function type is declared.

### Linkage

- **Requires:** [[Store]], [[Tape]], [[Var]], [[Settings]], [[Callback]] (`Mapper`), [[Random stream]], [[Error]], [[Tensor]], [[Option]].
- **Consumed by:** every layer, [[Compose]], [[Attention]], [[Recurrent]], and tests.

## Algorithm

1. `begin` copies the tape and bound parameters into a pass with the empty prefix, given settings, stream, no updates, and no visibility mask.
2. `run` copies the pass with `prefix = scoped(&pass.prefix, target.name)`, invokes the step with `Call{pass, input}`, and restores the caller's prefix on the returned pass.
3. `forward` seeds `Stream.seeded(seed)` and delegates to `begin` and `run`.
4. `evaluate` delegates to `forward` with `EVALUATION` and seed zero.
5. `commit` walks updates in order, calls `Store.upsert`, and freezes the name in the resulting store.
6. `assembleStore` inserts every local parameter under `scoped(&"", target.name)`, preserving frozen flags; `assemble` returns an empty store if assembly refuses, and duplicate names cannot occur in one store.
7. `freeze` and `unfreeze` map `Store.freeze`/`Store.unfreeze` over every assembled name, failing on the first unknown name.

## Negative Logic (Prohibited Paths)

- Do NOT keep mutable module state outside the pass; buffers leave through `updates` and are committed by the caller.
- Do NOT read parameters by raw tensor indices; always look up the bound variable by the scoped name.
- Do NOT leave buffers trainable; `commit` freezes every updated name.
- Do NOT re-derive parameter names at call sites; use `scoped` and the module's local names.

## Edge Cases

- A module with no parameters (activation, pooling, dropout) has an empty store; `assemble` is empty and `parameters` is zero.
- A step that fails propagates its `KitError` unchanged; the caller keeps the previous pass and store.
- `commit` with no updates returns the store unchanged.
- Calling `assemble` on a composed module keeps the nested names already present in its local store and adds only the root name.
- `assemble` answers an empty store when a local entry is missing or its prefixed name collides.

## Depth

DEPTH DEEP. The pass lifecycle, prefix rule, stream threading, and buffer commit live here. Deletion test: every layer would invent its own pass record and parameter naming, and composition would not agree on prefixes.

## Grill Log

- **Q:** Why is a step a `Mapper[Call, ...]` instead of a two-argument function type? **A:** One argument keeps every callback a role alias already in `Callback`. _Rationale:_ no inline function types and one call record carrying pass and input. _Rejected:_ a new per-module function alias in core. **RESOLVED**
- **Q:** Why thread the pass instead of mutating a context? **A:** Random streams, the tape, and buffer updates stay explicit values. _Rationale:_ a forward pass is reproducible from its pass, which makes evaluation and tests deterministic. _Rejected:_ a mutable context pointer. **RESOLVED**
- **Q:** Why freeze buffers in `commit`? **A:** Running statistics are state, not trainable parameters. _Rationale:_ optimizers filter by the frozen set, so a buffer never receives an update. _Rejected:_ a separate buffer store, which would force every save and bind path to handle two containers. **RESOLVED**

## Variants

- Rejected: a closed module-kind enum with a global dispatch table. The enum would force layers in different tiers to be declared in one place; a record with a step closure composes across tiers with no registry.

## Referenced by

[[Store]] · [[Compose]] · [[Linear]] · [[Embedding]] · [[Conv]] · [[Pool]] · [[Activation]] · [[Dropout]] · [[Norm]] · [[Attention]] · [[Recurrent]]
