---
type: module
path: "@root/src/Kit/Autograd/Engine/Control.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, hooks, checkpointing, no-grad, custom-gradient]
aliases: [Control, NoGrad, Checkpointing, Hooks]
---

# Control

> `@Kit.Autograd.Engine.Control`: no-grad inference scopes, gradient hooks run during the walk, custom backward rules, and activation checkpointing.

## Purpose

Provides execution controls over tape-recorded differentiation. `noGrad` runs a computation with recording paused and restores the prior recording state. `backward` runs the gradient walk with hooks on variables, so a hook changes every gradient upstream of its variable. `checkpoint` keeps one `Custom` node for a block instead of the block's intermediates, and replays the block in the backward pass. `customBackward` records a `Custom` node whose backward rule is a caller's function.

## Interface

### Signatures

```pudu
export type Hook = VarHook
export type Hooks = { byId: Map[Int, Hook] }
export type Block = Attempt[(Tape, Array[Var]), (Tape, Var)]
export type CustomVjp = Attempt[(Tape, Var)]

export fn noGrad[T](tape: &Tape, body: Attempt[Tape, (Tape, T)]) -> Taped[T]
export fn emptyHooks() -> Hooks
export fn registerHook(hooks: &Hooks, variable: &Var, hook: Hook) -> Hooks
export fn backward(tape: &Tape, output: &Var, hooks: &Hooks) -> Taped[Gradients]
export fn checkpoint(tape: &Tape, inputs: &Array[Var], block: Block) -> Taped[Var]
export fn customBackward(tape: &Tape, input: &Var, value: Tensor, vjp: CustomVjp) -> Taped[Var]
export fn lowered[T](tape: &Tape, dtype: DType, body: Attempt[Tape, (Tape, T)]) -> Taped[T]
```

### Governance

- `Hook` is the `VarHook` of [[Backward engine]]: it takes the tape and a variable and returns the tape and the variable. Its arithmetic is recorded, so second derivatives through a hooked gradient stay correct.
- `backward` runs the walk of [[Backward engine]] with the hooks in `hooks.byId`. Hooks run when their variable's gradient is complete, so a hook on an intermediate variable reaches the nodes upstream of it.
- `checkpoint` records one `Custom` node whose inputs are `inputs`. The forward pass runs with recording off, so the block's intermediate values are not kept.
- `lowered` runs `body` with a lowered region of `dtype` open on the tape, and restores the earlier `lowered` setting on the returned tape. The dtype is checked by [[Tape]] `lower`, so only `Float16` and `BFloat16` are accepted. The operations in the body choose their dtypes as described in [[Region]].
- `customBackward` records a `Custom` node with output `value` and input `input`. Its backward rule is `vjp`, which maps the output gradient to the input gradient.

### Linkage

- **Requires:** [[Backward engine]] (`VarHook`, `Gradients`, `backward` walk), [[Tape]], [[Callback]] (`TryMapper`, `TryTransform`), `Kit.Core.Errors.Error`.
- **Consumed by:** `Kit.Training`, [[test/Kit/AutogradTest]], [[test/Kit/GradientControlTest]].

## Algorithm

- `noGrad` saves `tape.recording`, runs `body(Tapes.pause(tape))`, and restores the original recording switch on the returned tape.
- `backward` passes `hooks.byId` to the engine walk. A hook for an intermediate variable runs before its producing node is differentiated, and a hook for a leaf runs after the walk.
- `checkpoint` runs `block` on a paused tape to obtain the output value and records one `Custom` node over `inputs`. Its backward rule runs `block` again on the tape it receives, and differentiates the result:
  - with recording off during backward, the replayed nodes are dropped after their gradient is taken;
  - with recording on, the replayed nodes stay on the tape, so second derivatives through the block are exact.
- Inside the backward pass, a tracked variable that the block reads without listing it in `inputs` is refused with `InvalidArgument`. Its gradient would otherwise be lost silently.
- `lowered` saves `tape.lowered`, opens the region with `Tape.lower`, runs `body`, and then sets `lowered` back to the saved value on the returned tape.
- `checkpoint` keeps the region that its block ran in. The repeated run during backward opens that same region again, so the replayed values have the dtype of the forward values.
- `customBackward` records a `Custom` node whose rule applies `vjp` to the output gradient, so the rule's own operations are recorded and differentiable.

## Negative Logic (Prohibited Paths)

- `noGrad` must never leave a paused tape recording when it exits.
- Do NOT keep the intermediates of a checkpointed block on the forward tape. Their storage is the purpose of the block.
- `lowered` must never leave its region open when it exits, even when `body` fails.
- Do NOT let a checkpointed block read a tracked variable that is not in `inputs`; the backward pass refuses it.
- Do NOT rewrite finished gradients to apply a hook. Use `backward`, so the hook runs inside the walk.

## Edge Cases

- A checkpoint on a paused tape records nothing new, and its output is untracked.
- Checkpointing a block that uses the same input twice lists that input once; its gradient is the sum over both uses.
- Hooks registered on a variable the walk never reaches change nothing.

## Depth

DEPTH DEEP. Clean functional control-flow combinators over immutable tapes. The module owns no walk of its own: hooks and replay run through the shared engine walk and the `Custom` rule.

## Grill Log

- **Q:** How does `noGrad` restore recording when called inside an already-paused tape?
  **A:** Save `let wasRecording = tape.recording` and restore `if wasRecording { Tapes.resume(&after) } else { Tapes.pause(&after) }`. _Rationale:_ nested `noGrad` scopes compose cleanly. _Rejected:_ unconditionally calling `resume`. **RESOLVED**
- **Q:** Why does a checkpoint replay its block in the backward pass instead of keeping the intermediates? **A:** Storing the intermediates is what checkpointing avoids. _Rationale:_ memory for the block is paid only during backward, and only for the block being differentiated. _Rejected:_ keeping the forward nodes, which is ordinary recording. **RESOLVED**
- **Q:** Why refuse a tracked variable the block reads without listing it in `inputs`? **A:** Its gradient would never reach the `Custom` node, so it would be lost without an error. _Rationale:_ a refusal is the only way to keep the gradient correct. _Rejected:_ silently ignoring the capture. **RESOLVED**

## Variants

- Rejected: a hook table applied after the walk. It cannot change gradients upstream of the hooked variable.

## Referenced by

[[src/Kit/Autograd/_MOC]] · [[Region]] · [[src/Kit/Training/Engine/Trainer]] · [[test/Kit/AutogradTest]] · [[test/Kit/GradientControlTest]]
