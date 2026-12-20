---
type: module
path: "@root/src/Kit/Autograd/Engine/Control.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, hooks, checkpointing, no-grad]
aliases: [Control, NoGrad, Checkpointing, Hooks]
---

# Control

> `@Kit.Autograd.Engine.Control`: no-grad inference scopes, gradient hooks, custom backward rules, and activation checkpointing.

## Purpose

Provides execution controls over tape-recorded differentiation: `noGrad` runs a computation with recording paused and restores the prior recording state; `applyHooks` transforms gradients registered by variable ID; `checkpoint` runs a block without retaining intermediate nodes during the initial pass and recomputes on demand for backward; `customGrad` pairs a forward pass with an explicit custom vector-Jacobian product.

## Interface

### Signatures

```pudu
export type Hook = Mapper[Var, Result[Var, KitError]]
export type Hooks = { byId: Map[Int, Hook] }
export type CustomVjp = Mapper[(Tape, Var), Result[(Tape, Var), KitError]]

export fn noGrad[T](tape: &Tape, body: Mapper[Tape, Result[(Tape, T), KitError]]) -> Result[(Tape, T), KitError]
export fn emptyHooks() -> Hooks
export fn registerHook(hooks: &Hooks, variable: &Var, hook: Hook) -> Hooks
export fn applyHooks(grads: &Gradients, hooks: &Hooks) -> Result[Gradients, KitError]
export fn checkpoint(tape: &Tape, input: &Var, block: Mapper[(Tape, Var), Result[(Tape, Var), KitError]]) -> Result[(Tape, Var), KitError]
export fn customBackward(tape: &Tape, seed: &Var, vjp: CustomVjp) -> Result[(Tape, Var), KitError]
```

### Linkage

- **Requires:** `Kit.Autograd.Engine.Backward`, `Kit.Autograd.Graph.Tape`, `Kit.Core.Errors.Error`, `Kit.Core.Functions.Callback`.
- **Consumed by:** `Kit.Training`, `test/Kit/AutogradTest`.

## Algorithm

- `noGrad` saves `tape.recording`, runs `body(Tapes.pause(tape))`, and restores the original recording switch on the returned tape.
- `applyHooks` walks registered variable IDs and replaces each matching gradient with `hook(grad)`.
- `checkpoint` evaluates `block` under `Tapes.pause` to inspect the output without storing intermediates, and when `tape.recording && input.tracked` replays `block` on the live tape at backward boundary.

## Negative Logic (Prohibited Paths)

- `noGrad` must never leave a previously paused tape recording when it exits.

## Depth

DEPTH DEEP. Clean functional control-flow combinators over immutable tapes.

## Grill Log

- **Q:** How does `noGrad` restore recording when called inside an already-paused tape?
  **A:** Save `let wasRecording = tape.recording` and restore `if wasRecording { Tapes.resume(&after) } else { Tapes.pause(&after) }`. _Rationale:_ nested `noGrad` scopes compose cleanly. _Rejected:_ unconditionally calling `resume`. **RESOLVED**

## Referenced by

[[src/Kit/Autograd/_MOC]] · [[test/Kit/AutogradTest]]
