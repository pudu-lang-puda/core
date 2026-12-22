---
type: module
path: "@root/src/Kit/Autograd/Rules/Backward.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, autograd, rules, backward]
aliases: [Backward, Kit.Autograd.Rules.Backward]
---

# Backward

> `@Kit.Autograd.Rules.Backward`: the gradient rule of every recorded operation.

## Purpose

Maps each recorded operation to one gradient rule through a `const` table keyed by `Op`. A rule receives the node and its output gradient and answers one gradient per input. Rules are written in recorded operations, never raw kernels, so the gradients they compute are themselves differentiable and higher-order gradients need no special path. The `Custom` entry is the one exception: its rule is the caller's function, stored on the node, and it is differentiable only as far as the caller's function records its operations.

## Interface

### Signatures

```pudu
export type Request = { tape: Tape, node: Node, grad: Var }
export type Rule = Mapper[Request, Taped[Array[Var]]]
export fn differentiate(request: Request) -> Taped[Array[Var]]
```

### Governance

- Every `Op` has one rule in the `RULES` const table; a missing entry fails with `UnsupportedOperation`.
- Binary rules reduce each contribution back to its input shape with recorded `sumTo`.
- Rules answer one gradient per node input in input order, including constant inputs; the engine discards gradients of untracked variables.
- A rule never mutates the node or tape; it threads the tape returned by recorded operations.
- The `Custom` entry checks what the node's rule answers before the engine accumulates it: the gradient count must equal the input count, and each gradient must have its input's shape. Either mismatch is refused with `ShapeMismatch`.

### Linkage

- **Requires:** [[Tape]], [[Op]], [[Arith]], [[Structure]], [[Pointwise]], [[Reduce]], [[Callback]] (`Mapper`).
- **Consumed by:** [[Backward engine]].

## Algorithm

1. `differentiate` looks up `node.op` in `RULES` and calls the rule.
2. Arithmetic rules: add passes `g` to both sides reduced; subtract negates for the right; multiply scales `g` by each opposite input; divide yields `g / b` and `-(g * out) / b`; negate negates; scale repeats the scalar; shift passes through; power multiplies by `p * x^(p-1)`.
3. Activation rules: exp uses the output; log divides; tanh uses `1 - out^2`; sigmoid uses `out * (1 - out)`; relu multiplies by the constant positive mask.
4. Matrix product: `g @ b^T` and `a^T @ g`, each summed back over broadcast batch axes.
5. Shape rules: reshape re-reads the gradient in the source shape; permute applies the inverse order; broadcast sums down to the source shape; sum-to broadcasts back.
6. Axis sum restores the reduced axis and broadcasts; gather scatters rows back; scatter-add gathers rows back.
7. Pointwise kinds (`SquareRoot`, `Sine`, `Cosine`, `ErrorFunction`, `Softplus`, `Absolute`, `Maximum`, `Minimum`, `Choose`) map in the same table to the rule functions in [[Pointwise]]. Those bodies are not written in this module.
8. `Custom` runs the rule stored on the node with the walked tape, the node, and the output gradient. It returns the rule's tape and gradients after the checks in Governance.
9. `Cast` casts the output gradient back to the dtype of the input with one recorded `Cast` node. The gradient therefore arrives in the parameter's own dtype, and it stays differentiable.

## Negative Logic (Prohibited Paths)

- Do NOT write a rule with raw kernels or constant gradients. Higher-order differentiation requires rules to run through the tape.
- Do NOT omit reduction of a broadcast operand's gradient to its input shape.
- Do NOT branch over operation kinds outside the table.
- Do NOT write a pointwise rule body in this module. The body belongs in [[Pointwise]], and that module must not import this one.
- Do NOT answer a `Custom` gradient without the count and shape checks; a wrong rule would otherwise corrupt every gradient upstream.

## Edge Cases

- A `Cast` whose gradient already has the input's dtype records no node.
- Scalar scale with factor zero yields zero gradients through that branch without special casing.
- Gather with repeated indices relies on `indexAdd` accumulation; the gradient of both accesses is the sum.
- Power with exponent zero produces `p * x^-1 * g` evaluated as zero times the lowered term, which may be NaN at zero; callers avoid zero-exponent power at zero.
- A `Custom` rule that returns a gradient of the wrong shape is refused even when the values would be correct, because the engine cannot add a gradient of another shape to an accumulated one.

## Depth

DEPTH DEEP. One rule per operation, each expressing the exact dual operation on the tape. Deletion test: backward rules would be inlined into the engine and second-order gradients would become impossible.

## Grill Log

- **Q:** Why write rules as recorded operations? **A:** So gradients are differentiable. _Rationale:_ second and third derivatives fall out of running the engine again on the extended tape. _Rejected:_ raw tensor formulas for rules, which would stop at first order. **RESOLVED**
- **Q:** Why does `differentiate` return a tape? **A:** Rules append gradient-computation nodes. _Rationale:_ the engine threads one tape and the extension remains topologically ordered. _Rejected:_ building gradients off-tape and splicing them later. **RESOLVED**
- **Q:** Should rules depend on tensor helpers directly? **A:** Only for shape facts such as `reducedShape`; all arithmetic goes through taped ops. _Rationale:_ keeps the dual-op invariant while avoiding recording shape metadata. _Rejected:_ raw view helpers inside gradient math. **RESOLVED**

## Variants

- Rejected: a match-ladder in `differentiate`; the table makes coverage explicit and satisfies the kind-dispatch law.

## Referenced by

[[Backward engine]]
[[Pointwise]]
[[Region]]
[[test/Kit/GradientControlTest]]
