---
type: module
path: "@root/src/Kit/Autograd/Graph/Op.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, autograd, graph, op]
aliases: [Op, Kit.Autograd.Graph.Op]
---

# Op

> `@Kit.Autograd.Graph.Op`: the closed set of differentiable operations a tape records.

## Purpose

Names every operation the tape can record as a `Kind`, and pairs each kind with its name and arity through one `const` table. The backward rules table in [[Backward]] is keyed by the same enum, so an operation without a rule is a missing entry rather than an unhandled branch.

## Interface

### Signatures

```pudu
export type Op =
  | Add | Subtract | Multiply | Divide
  | Negate | Scale | Shift | Power
  | Exp | Log | Tanh | Sigmoid | Relu
  | MatrixProduct | Reshape | Permute | BroadcastTo
  | SumTo | SumAlong | Gather | ScatterAdd
  | SquareRoot | Sine | Cosine | ErrorFunction | Softplus
  | Absolute | Maximum | Minimum | Choose | Cast | Custom

export type OpInfo = { name: Str, arity: Int }

export fn info(op: Op) -> OpInfo
```

### Governance

- Every recorded operation has exactly one `OpInfo` in the `INFOS` const table keyed by `Op`.
- Unknown kinds answer the `UNKNOWN` fallback; unreachable while the table is complete.
- The module imports nothing and holds no tensor or tape types; it is the lowest tier of the unit.

### Linkage

- **Requires:** none.
- **Consumed by:** [[Tape]] (node recording), [[Arith]], [[Structure]], [[Smooth]], and [[Select]] (operation recording), [[Region]] (`Cast` nodes), [[Backward]] (rule table), [[Pointwise]] (pointwise rule bodies), [[Backward engine]].

## Algorithm

1. `info(op)` looks `op` up in `INFOS` and answers its `OpInfo` or `UNKNOWN`.
2. Recording modules pass the `Op` variant directly to `Tape.record`.

## Negative Logic (Prohibited Paths)

- Do NOT branch on an operation kind to recover its name or arity; read the table.
- Do NOT add an operation without its entry in `INFOS` and its rule in `Rules.Backward`.

## Edge Cases

- `Scale`, `Shift`, and `Power` carry one tensor input and one scalar parameter, so their arity is one.
- `Gather` and `ScatterAdd` carry index lists in params and one tensor input.
- `SquareRoot`, `Sine`, `Cosine`, `ErrorFunction`, `Softplus`, and `Absolute` have arity one. `Maximum` and `Minimum` have arity two.
- `Choose` has arity three: a `Bool` mask, then the two branches. The mask is a constant and receives no gradient.
- `Cast` has arity one and name `cast`. It converts its input to the dtype named in its params, and its gradient is cast back by the rule in [[Backward]].
- `Custom` is variadic and records arity zero, the convention `Concat` follows. The input count comes from the call that records the node. Its gradient comes from the rule stored on the node, not from the rule table, so the table holds one `Custom` entry for every custom node (see [[Tape]]).

## Depth

DEPTH SHALLOW. One enum and one lookup table. Deletion test: names and arities would be scattered across rules and diagnostics.

## Grill Log

- **Q:** Why a closed enum instead of a string operation name? **A:** Exhaustiveness and a keyed rule table. _Rationale:_ strings drift silently; the enum makes a missing rule a table hole. _Rejected:_ string dispatch. **RESOLVED**
- **Q:** Why store name and arity in a const table? **A:** Every consumer reads the same facts. _Rationale:_ diagnostics and checks should not restate arity per call. _Rejected:_ pattern matching inside `info`. **RESOLVED**

## Variants

- Rejected: per-operation function values stored in nodes. Nodes remain plain data so the tape can be inspected and revisited.

## Referenced by

[[Tape]] · [[Arith]] · [[Structure]] · [[Smooth]] · [[Select]] · [[Region]] · [[Backward]] · [[Pointwise]] · [[Backward engine]]
