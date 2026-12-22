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
export type CustomRule = { pull: Attempt[(Tape, Node, Var), (Tape, Array[Var])] }
export type Node = { op: Op, inputs: Array[Var], output: Var, params: Params, custom: Option[CustomRule] }
export type Tape = { nodes: Array[Node], next: Int, recording: Bool, lowered: Option[DType], watched: Bool }
export type Taped[T] = Threaded[Tape, T]

export fn empty() -> Tape
export fn leaf(tape: &Tape, value: Tensor) -> (Tape, Var)
export fn constant(tape: &Tape, value: Tensor) -> (Tape, Var)
export fn detach(tape: &Tape, variable: &Var) -> (Tape, Var)
export fn pause(tape: &Tape) -> Tape
export fn resume(tape: &Tape) -> Tape
export fn record(tape: &Tape, op: Op, inputs: Array[Var], value: Tensor, params: Params) -> (Tape, Var)
export fn recordCustom(tape: &Tape, inputs: &Array[Var], value: Tensor, rule: CustomRule) -> (Tape, Var)
export fn length(tape: &Tape) -> Int
export fn configured(settings: &RuntimeSettings) -> Fallible[Tape]
export fn lower(tape: &Tape, dtype: Option[DType]) -> Fallible[Tape]
export fn watch(tape: &Tape, on: Bool) -> Tape
```

### Governance

- A tape is immutable. Every operation returns the next tape; identities are assigned from `next` and never reused.
- `record` adds a node only when `recording` is true and at least one input is tracked; otherwise the output is untracked.
- Pausing suppresses recording for all operations built on `record`; resuming turns it back on. Both are value transformations.
- `detach` answers a constant with the same tensor value; gradients stop at the returned variable.
- `custom` is `None` for every operation except `Custom`. A `Custom` node holds the rule that differentiates it, and the rule's `pull` reads the node's inputs and output.
- `recordCustom` follows the pruning rule of `record`: it appends a `Custom` node only when recording is on and some input is tracked, and otherwise answers an untracked variable.
- `lowered` is the element type of an open lowered region, or `None` when no region is open. [[Region]] reads it to choose each operation's dtype.
- `lower` accepts only `Float16` and `BFloat16`, and refuses any other dtype with `UnsupportedDType`. `None` leaves no region open.
- `watched` turns on the NaN checks of [[Backward engine]]. `watch` sets it and changes no other field.
- `configured` answers an empty tape with recording on. Its `lowered` is `autocastCpuDtype` when `autocastCpuEnabled` holds, otherwise `autocastDtype` when `autocastEnabled` holds, otherwise `None`. Its `watched` is set when `anomalyEnabled` and `anomalyCheckNan` both hold. A dtype outside `Float16` and `BFloat16` is refused as in `lower`.

### Linkage

- **Requires:** [[Op]], [[Tensor]], [[DType]], [[RuntimeConfig]] (`RuntimeSettings`), [[Callback]] (`TryMapper`), `Kit.Core.Errors.Error` (`KitError`, `Threaded`, `Fallible`).
- **Consumed by:** [[Arith]], [[Structure]], [[Backward]], [[Backward engine]], [[Control]] (`customBackward`, `checkpoint`), [[Region]], [[Composite functions]], [[Gradcheck]], and every differentiable module in `Kit.Nn`.

## Algorithm

1. `empty()` starts with no nodes, next identity zero, and recording on.
2. `fresh` copies the tape with `next` incremented and builds a `Var` with identity `tape.next`.
3. `leaf` makes a tracked variable; `constant` makes an untracked one.
4. `record` computes whether any input is tracked while recording; it answers a fresh variable and appends one `Node` when tracked.
5. `pause` and `resume` copy the tape with the recording flag cleared or set.
6. `recordCustom` builds a `Custom` node that holds the given rule, under the same pruning as step 4.
7. `configured` reads the autocast and anomaly fields of the settings, sets `lowered` and `watched` from them, and answers the empty tape. `lower` and `watch` copy the tape with one field replaced.

## Negative Logic (Prohibited Paths)

- Do NOT mutate a tape or a node in place. Tapes are values shared by branches of a computation.
- Do NOT record a node for an operation whose inputs are all untracked; the graph stays pruned.
- Do NOT drop input variables from a node; backward rules need their values and shapes.
- Do NOT give a node of another kind a custom rule; the rule table reads `custom` only for `Custom`.
- Do NOT set `lowered` to a dtype other than `Float16` or `BFloat16`. Use `lower`, which refuses the rest.

## Edge Cases

- Recorded operations on a paused tape still answer new variables and identities; they add no node.
- A constant result of a tracked operation still receives a fresh identity; the node is kept because an input is tracked.
- Two constants can share a value tensor; their identities remain distinct.
- A `Custom` node recorded on a paused tape adds no node, and its output is an untracked variable, as with any other operation.

## Depth

DEPTH DEEP. The module owns identities, pruning, and the recording switch. Deletion test: every operation would have to manage identities and pruning itself and would disagree.

## Grill Log

- **Q:** Is the tape mutable state or a value? **A:** A value threaded explicitly. _Rationale:_ higher-order differentiation and paused regions become ordinary functions over values, with no hidden global state. _Rejected:_ a mutable global tape pointer. **RESOLVED**
- **Q:** Why record nodes in execution order instead of sorting by identity? **A:** Execution order is topological by construction. _Rationale:_ backward walks the array in reverse once. _Rejected:_ sorting with a graph traversal per backward call. **RESOLVED**
- **Q:** Why prune nodes whose inputs are all untracked? **A:** Constant subgraphs carry no gradient. _Rationale:_ masks and constants stay out of the graph and do not enlarge backward walks. _Rejected:_ recording every operation unconditionally. **RESOLVED**
- **Q:** Why does a custom rule live on the node instead of in the rule table? **A:** The rule table is keyed by the closed `Op` enum and cannot hold one caller's function. The `Custom` entry stays in the table and runs the node's own rule. _Rationale:_ each custom operation brings its own backward function without widening the enum for each caller. _Rejected:_ a registry of named closures, which would be mutable shared state. **RESOLVED**

- **Q:** Why is the lowered dtype a field of the tape and not a setting read at each operation?
  **A:** The region is part of the value that every operation receives. _Rationale:_ a checkpointed block replays in the same region, and a higher-order walk sees the region it was recorded in. _Rejected:_ reading the runtime settings at each operation, which would apply the current settings to work recorded under another policy. **RESOLVED**

## Variants

- Rejected: a tape with parent pointers per variable. Nodes already hold their inputs, which is sufficient for reverse and second-order walks.

## Referenced by

[[Arith]] · [[Structure]] · [[Backward]] · [[Backward engine]] · [[Control]] · [[Region]] · [[Composite functions]] · [[Gradcheck]] · [[test/Kit/GradientControlTest]] · [[src/Kit/Nn/Losses/Preference]] · [[src/Kit/Peft/Adapters/Decomposed]] · [[src/Kit/Peft/Adapters/Prefix]]
