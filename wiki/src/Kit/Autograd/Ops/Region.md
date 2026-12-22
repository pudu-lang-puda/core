---
type: module
path: "@root/src/Kit/Autograd/Ops/Region.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, ops, region, precision]
aliases: [Region, Kit.Autograd.Ops.Region]
---

# Region

> `@Kit.Autograd.Ops.Region`: which element type each operation computes in while a lowered region is open.

## Purpose

Chooses the element type of each operation inside a lowered region. A region is opened on a tape with [[Control]] `lowered`, and its dtype is stored on the tape as `lowered`. While the region is open, the operations of [[Arith]], [[Structure]], [[Smooth]], and [[Select]] call `prepared` on their inputs before they compute. `prepared` casts each floating input to the dtype that the operation's role requires. Outside a region, inputs pass through unchanged.

## Interface

### Signatures

```pudu
export fn cast(tape: &Tape, input: &Var, dtype: DType) -> Taped[Var]
export fn prepared(tape: &Tape, op: Op, inputs: &Array[Var]) -> Taped[Array[Var]]
```

### Governance

- `cast` records one `Cast` node in [[Op]]. Its gradient is cast back to the input's dtype by the rule in [[Backward]], so a gradient returns in the parameter's own dtype.
- When the input already has the requested dtype, `cast` answers the input itself and records no node.
- `cast` accepts floating dtypes on both sides only. Any other dtype is refused with `UnsupportedDType`.
- `prepared` returns the inputs unchanged when `tape.lowered` is `None`.
- The table `ROLES` is a `const` factory table keyed by `Op`. It holds one `Role` for each operation that a region changes. An operation without an entry computes in the dtype of its input.

### Roles

| Role | Operations | Rule for each floating input |
| ---- | ---------- | ---------------------------- |
| `Lower` | `MatrixProduct` | Cast to the lowered dtype. |
| `Widen` | `SumTo`, `SumAlong`, `Exp`, `Log`, `Power`, `ErrorFunction`, `Softplus`, `SquareRoot` | Cast to `Float32` when narrower than `Float32`. Wider inputs stay. |
| `Together` | `Add`, `Subtract`, `Multiply`, `Divide`, `Maximum`, `Minimum`, `Concat` | Cast to the dtype the inputs promote to. |

Non-floating inputs are never cast. Each cast in `Together` returns its gradient in the input's own dtype.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[DType]], [[Tensor]], [[Error]].
- **Consumed by:** [[Arith]], [[Structure]], [[Smooth]], [[Select]].
- **Opened through:** [[Control]] (`lowered`) and [[Tape]] (`lower`).

## Algorithm

1. `prepared` reads `tape.lowered`. When it is `None`, it answers the inputs.
2. Otherwise it looks up `op` in `ROLES`. A missing entry answers the inputs.
3. For a `Lower` role, each floating input is cast to the lowered dtype.
4. For a `Widen` role, each floating input narrower than `Float32` is cast to `Float32`.
5. For a `Together` role, the dtype of the inputs is promoted, and each floating input is cast to that dtype.
6. `cast` checks the dtypes, answers the input when they are equal, and otherwise computes the converted value and records one `Cast` node with `Tape.record`.

## Negative Logic (Prohibited Paths)

- Do NOT cast an operand inside an operation's own body. Each operation calls `prepared`, so the choice lives in one table.
- Do NOT write an if-ladder over operation kinds to choose a role. Read `ROLES`.
- Do NOT cast a non-floating tensor. Integer masks and index lists keep their dtype.
- Do NOT compute a sum or an exponential in the lowered dtype. Those roles widen to `Float32` so that they keep their precision.
- Do NOT store the region in global state. The region is a field of the tape value.

## Edge Cases

- A product whose inputs already have the lowered dtype records no cast node.
- A `Together` operation with inputs of one dtype casts nothing.
- A `Widen` operation on `Float64` inputs leaves them at `Float64`.
- A region opened with a non-half dtype never reaches `prepared`, because [[Tape]] `lower` refuses it first.

## Depth

DEPTH MODERATE. Three roles, one table, and one cast operation. Deletion test: without this module every operation would repeat the promotion and widening rules, and the rules would drift apart.

## Grill Log

- **Q:** Why are casts recorded nodes and not plain conversions?
  **A:** A recorded cast gives its gradient back in the dtype of its input. _Rationale:_ a parameter in `Float32` receives a `Float32` gradient even when the product used `Float16`, and the gradient stays on the tape for higher orders. _Rejected:_ an unrecorded conversion, whose gradient would arrive in the lowered dtype. **RESOLVED**
- **Q:** Why does the region live on the tape and not in global state?
  **A:** The tape is a value that is threaded through every operation. _Rationale:_ a nested or checkpointed block keeps its own region, and a region cannot leak into a caller's computation. _Rejected:_ a global precision flag, which would change every computation that runs while it is set. **RESOLVED**
- **Q:** Why do reductions and exponentials widen?
  **A:** Sums lose low-order bits in 16 bits, and exponentials overflow there. _Rationale:_ products are most of the work and tolerate low precision, while these operations need the range and digits of `Float32`. _Rejected:_ lowering every operation, which makes sums and exponentials wrong. **RESOLVED**

## Variants

- Rejected: a per-operation flag set by the caller. A caller would have to remember the flag at every site, and the table keeps the choice in one place.

## Referenced by

[[src/Kit/Autograd/_MOC]] · [[Control]] · [[Arith]] · [[Structure]] · [[Smooth]] · [[Select]] · [[test/Kit/MixedPrecisionTest]] · [[src/Kit/Training/Engine/Trainer]]
