---
type: module
path: "@root/src/Kit/Autograd/Engine/Backward.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, engine, backward]
aliases: [Backward engine, Kit.Autograd.Engine.Backward]
---

# Backward engine

> `@Kit.Autograd.Engine.Backward`: reverse accumulation over a tape.

## Purpose

Walks the tape from its last recorded node to its first, handing each node with a gradient its output gradient through the rule table, and accumulating contributions per input with recorded additions. The walk covers only the nodes present when it starts; gradient arithmetic is appended behind them, so the extended tape can be differentiated again.

## Interface

### Signatures

```pudu
export type Gradients = { byId: Map[Int, Var] }
export fn backward(tape: &Tape, output: &Var) -> Taped[Gradients]
export fn backwardFrom(tape: &Tape, output: &Var, seed: &Var) -> Taped[Gradients]
export type VarHook = Attempt[(Tape, Var)]
export fn backwardHooked(tape: &Tape, output: &Var, seed: &Var, hooks: &Map[Int, VarHook]) -> Taped[Gradients]
export fn backwardWithin(tape: &Tape, output: &Var, seed: &Var, first: Int) -> Taped[Gradients]
export fn gradOf(grads: &Gradients, variable: &Var) -> Option[Var]
export fn grad(tape: &Tape, output: &Var, inputs: &Array[Var]) -> Taped[Array[Var]]
```

### Governance

- `backward` requires a single-element output and seeds with ones of the output shape; `backwardFrom` requires the seed shape to equal the output shape.
- Loop bounds are fixed before the walk: `position` starts at the tape length before any rule appends nodes.
- Only tracked inputs accumulate gradients; gradients of untracked inputs are discarded.
- `backwardHooked` runs the hook registered for a variable once that variable's gradient is complete. For an intermediate variable this is before the node that produced it is differentiated, so a change the hook makes reaches every variable upstream. For a leaf it is after the walk. A hook that changes the shape of its gradient is refused with `ShapeMismatch`.
- Hooks take and return the tape, so their arithmetic is recorded and second derivatives of a hooked gradient stay correct.
- The walk runs outside any lowered region. It sets `lowered` to `None` for its own rules and restores the tape's earlier `lowered` setting at the end.
- A watched tape, one with `watched` set, runs two checks. First, the recorded values are searched in execution order, and the first operation whose output holds NaN is refused with `UndefinedResult`. The message names the operation and its node position. Second, after every rule the answered gradients are checked, and the first NaN is refused with `UndefinedResult`. The message names the operation whose gradient it is, its node position, and the input index.
- Infinities are never refused. Only NaN is checked.
- An unwatched walk does no checks, and a NaN passes through unchanged.
- `backwardWithin(tape, output, seed, first)` visits only the nodes from position `first` on. The loop bound is still fixed when the walk starts.
- All entries share one walk: `backwardFrom` runs `backwardHooked` with no hooks, and `backwardWithin` starts that walk at `first`.
- `grad` answers a zero constant for an input the output never reached, preserving the input order.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Backward rules]], [[Create]], [[Tensor]].
- **Consumed by:** [[Gradcheck]], `Kit.Nn.State.Store` (`gradientsOf`), and training loops.

## Algorithm

1. `backward` validates the output holds one element, creates a ones seed as a constant, and delegates to `backwardFrom`.
2. `backwardFrom` validates the seed shape, starts `grads` with the output identity mapped to the seed, and walks `position` from the initial tape length minus one down to zero. `backwardHooked` runs the same walk, and `backwardWithin` stops it at `first` instead of zero.
3. When `position` reaches a node, every hook registered for that node's output runs on the completed gradient, and the returned gradient replaces the stored one.
4. For each node with an incoming gradient, `Rules.differentiate` appends gradient nodes and returns one gradient per input. For each tracked input, the new gradient is added to any existing gradient by identity using recorded `Arith.add`; first contributions are stored directly.
5. After the walk, the hooks for leaves, which no node in the walked range produced, run on their accumulated gradients.
6. `gradOf` looks up a variable identity; `grad` runs `backward` and maps the requested inputs to gradients or zero constants.

## Negative Logic (Prohibited Paths)

- Do NOT recompute the loop bound from the growing tape; doing so would walk the gradient nodes too and diverge.
- Do NOT seed a multi-element output implicitly; callers use `backwardFrom` with a seed.
- Do NOT drop accumulation when a variable is used more than once.
- Do NOT run the walk inside a lowered region. The rules must record in the dtype of the tape's own values.
- Do NOT search for NaN in gradients before the forward values. A NaN made going forward would then be blamed on the last operation.
- Do NOT run a hook on an intermediate variable after its producing node. Gradients upstream of that node would already be computed from the unhooked value.

## Edge Cases

- A watched walk over a gradient with an infinite entry continues. The infinity is answered as it is.
- An output that depends on no leaf yields an empty map and zero gradients for requested inputs.
- A paused region produces untracked intermediates; backward stops at them and yields zero for inputs that only fed that region.
- Re-running backward on the walked tape produces higher-order derivatives, including mixed partials through accumulated sums.
- A hook keyed by a variable the walk never reaches changes nothing, because that variable has no gradient to replace.

## Depth

DEPTH DEEP. Reverse accumulation, accumulation by identity, seeding, and higher-order extension live here. Deletion test: every caller would duplicate the reverse walk and seed rules.

## Grill Log

- **Q:** Why accumulate with recorded additions? **A:** So the accumulated gradient is itself differentiable. _Rationale:_ higher-order gradients through shared subgraphs stay exact. _Rejected:_ accumulating raw tensors off-tape. **RESOLVED**
- **Q:** Why keep gradients keyed by variable identity? **A:** A variable is defined by its tape identity, not by value. _Rationale:_ two variables with equal values are distinct graph points. _Rejected:_ keying by tensor value or position. **RESOLVED**
- **Q:** Why does `grad` return zero for unreached inputs? **A:** Callers expect one gradient per requested input. _Rationale:_ zero is the correct derivative of a function independent of an argument. _Rejected:_ omitting unreached inputs. **RESOLVED**
- **Q:** Why run hooks inside the walk instead of rewriting the finished gradients? **A:** A hook on an intermediate variable changes upstream gradients only if it runs before they are computed. _Rationale:_ a hook such as gradient clipping or scaling then acts on the whole graph it belongs to. _Rejected:_ post-walk rewriting, which changes only the gradients already stored and never reaches upstream variables. **RESOLVED**

- **Q:** Why are the recorded values searched before the gradients?
  **A:** A NaN made going forward reaches the gradients later, so a search of gradients alone blames the last operation. _Rationale:_ the first NaN in execution order names the operation that made it. _Rejected:_ checking gradients only, which reports the wrong operation for a NaN that began in the forward pass. **RESOLVED**

## Variants

- Rejected: recursive backward from the output. Reverse node order is iterative, avoids stack growth, and matches tape order.

## Referenced by

[[Gradcheck]] · [[Control]] · `Kit.Nn.State.Store` · [[test/Kit/GradientControlTest]]
