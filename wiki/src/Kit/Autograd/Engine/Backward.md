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
export fn backward(tape: &Tape, output: &Var) -> Result[(Tape, Gradients), KitError]
export fn backwardFrom(tape: &Tape, output: &Var, seed: &Var) -> Result[(Tape, Gradients), KitError]
export fn gradOf(grads: &Gradients, variable: &Var) -> Option[Var]
export fn grad(tape: &Tape, output: &Var, inputs: &Array[Var]) -> Result[(Tape, Array[Var]), KitError]
```

### Governance

- `backward` requires a single-element output and seeds with ones of the output shape; `backwardFrom` requires the seed shape to equal the output shape.
- Loop bounds are fixed before the walk: `position` starts at the tape length before any rule appends nodes.
- Only tracked inputs accumulate gradients; gradients of untracked inputs are discarded.
- `grad` answers a zero constant for an input the output never reached, preserving the input order.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Backward rules]], [[Create]], [[Tensor]].
- **Consumed by:** [[Gradcheck]], `Kit.Nn.State.Store` (`gradientsOf`), and training loops.

## Algorithm

1. `backward` validates the output holds one element, creates a ones seed as a constant, and delegates to `backwardFrom`.
2. `backwardFrom` validates the seed shape, starts `grads` with the output identity mapped to the seed, and walks `position` from the initial tape length minus one down to zero.
3. For each node with an incoming gradient, `Rules.differentiate` appends gradient nodes and returns one gradient per input.
4. For each tracked input, the new gradient is added to any existing gradient by identity using recorded `Arith.add`; first contributions are stored directly.
5. `gradOf` looks up a variable identity; `grad` runs `backward` and maps the requested inputs to gradients or zero constants.

## Negative Logic (Prohibited Paths)

- Do NOT recompute the loop bound from the growing tape; doing so would walk the gradient nodes too and diverge.
- Do NOT seed a multi-element output implicitly; callers use `backwardFrom` with a seed.
- Do NOT drop accumulation when a variable is used more than once.

## Edge Cases

- An output that depends on no leaf yields an empty map and zero gradients for requested inputs.
- A paused region produces untracked intermediates; backward stops at them and yields zero for inputs that only fed that region.
- Re-running backward on the walked tape produces higher-order derivatives, including mixed partials through accumulated sums.

## Depth

DEPTH DEEP. Reverse accumulation, accumulation by identity, seeding, and higher-order extension live here. Deletion test: every caller would duplicate the reverse walk and seed rules.

## Grill Log

- **Q:** Why accumulate with recorded additions? **A:** So the accumulated gradient is itself differentiable. _Rationale:_ higher-order gradients through shared subgraphs stay exact. _Rejected:_ accumulating raw tensors off-tape. **RESOLVED**
- **Q:** Why keep gradients keyed by variable identity? **A:** A variable is defined by its tape identity, not by value. _Rationale:_ two variables with equal values are distinct graph points. _Rejected:_ keying by tensor value or position. **RESOLVED**
- **Q:** Why does `grad` return zero for unreached inputs? **A:** Callers expect one gradient per requested input. _Rationale:_ zero is the correct derivative of a function independent of an argument. _Rejected:_ omitting unreached inputs. **RESOLVED**

## Variants

- Rejected: recursive backward from the output. Reverse node order is iterative, avoids stack growth, and matches tape order.

## Referenced by

[[Gradcheck]] · `Kit.Nn.State.Store`
