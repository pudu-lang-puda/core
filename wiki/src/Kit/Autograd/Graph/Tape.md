---
type: module
path: "@root/src/Kit/Autograd/Graph/Tape.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, graph, tape]
aliases: [Tape, Kit.Autograd.Graph.Tape]
---

# Tape

> `@Kit.Autograd.Graph.Tape`: the record of differentiable work: variables, the nodes that made them, and the recording switch.

## Purpose

Holds the dynamic computational graph as a value. Every differentiated operation answers the next tape beside its result variable, so node order is execution order and therefore topological order. Variables carry a tape identity and whether gradients flow to them; a node is recorded only while recording is on and some input is tracked, and unrecorded work stays plain tensor arithmetic.

## Interface

### Signatures

```pudu
export type Var = { id: Int, value: Tensor, tracked: Bool }
export type Params = { scalar: Float64, axis: Int, keep: Bool, shape: Array[Int], order: Array[Int] }
export const NO_PARAMS: Params
export type Node = { op: Op, inputs: Array[Var], output: Var, params: Params }
export type Tape = { nodes: Array[Node], next: Int, recording: Bool }

export fn empty() -> Tape
export fn leaf(tape: &Tape, value: Tensor) -> (Tape, Var)
export fn constant(tape: &Tape, value: Tensor) -> (Tape, Var)
export fn detach(tape: &Tape, variable: &Var) -> (Tape, Var)
export fn pause(tape: &Tape) -> Tape
export fn resume(tape: &Tape) -> Tape
export fn record(tape: &Tape, op: Op, inputs: Array[Var], value: Tensor, params: Params) -> (Tape, Var)
export fn length(tape: &Tape) -> Int
```

### Governance

- A tape is immutable. Every operation returns the next tape; identities are assigned from `next` and never reused.
- `record` adds a node only when `recording` is true and at least one input is tracked; otherwise the output is untracked.
- Pausing suppresses recording for all operations built on `record`; resuming turns it back on. Both are value transformations.
- `detach` answers a constant with the same tensor value; gradients stop at the returned variable.

### Linkage

- **Requires:** [[Op]], [[Tensor]].
- **Consumed by:** [[Arith]], [[Structure]], [[Backward]], [[Backward engine]], [[Composite functions]], [[Gradcheck]], and every differentiable module in `Kit.Nn`.

## Algorithm

1. `empty()` starts with no nodes, next identity zero, and recording on.
2. `fresh` copies the tape with `next` incremented and builds a `Var` with identity `tape.next`.
3. `leaf` makes a tracked variable; `constant` makes an untracked one.
4. `record` computes whether any input is tracked while recording; it answers a fresh variable and appends one `Node` when tracked.
5. `pause` and `resume` copy the tape with the recording flag cleared or set.

## Negative Logic (Prohibited Paths)

- Do NOT mutate a tape or a node in place. Tapes are values shared by branches of a computation.
- Do NOT record a node for an operation whose inputs are all untracked; the graph stays pruned.
- Do NOT drop input variables from a node; backward rules need their values and shapes.

## Edge Cases

- Recorded operations on a paused tape still answer new variables and identities; they add no node.
- A constant result of a tracked operation still receives a fresh identity; the node is kept because an input is tracked.
- Two constants can share a value tensor; their identities remain distinct.

## Depth

DEPTH DEEP. The module owns identities, pruning, and the recording switch. Deletion test: every operation would have to manage identities and pruning itself and would disagree.

## Grill Log

- **Q:** Is the tape mutable state or a value? **A:** A value threaded explicitly. _Rationale:_ higher-order differentiation and paused regions become ordinary functions over values, with no hidden global state. _Rejected:_ a mutable global tape pointer. **RESOLVED**
- **Q:** Why record nodes in execution order instead of sorting by identity? **A:** Execution order is topological by construction. _Rationale:_ backward walks the array in reverse once. _Rejected:_ sorting with a graph traversal per backward call. **RESOLVED**
- **Q:** Why prune nodes whose inputs are all untracked? **A:** Constant subgraphs carry no gradient. _Rationale:_ masks and constants stay out of the graph and do not enlarge backward walks. _Rejected:_ recording every operation unconditionally. **RESOLVED**

## Variants

- Rejected: a tape with parent pointers per variable. Nodes already hold their inputs, which is sufficient for reverse and second-order walks.

## Referenced by

[[Arith]] · [[Structure]] · [[Backward]] · [[Backward engine]] · [[Composite functions]] · [[Gradcheck]]
