---
type: module
path: "@root/src/Kit/Autograd/Rules/Pointwise.pudu"
fidelity: Active
subsystem: "[[Differentiation]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, autograd, rules, pointwise]
aliases: [Pointwise, Kit.Autograd.Rules.Pointwise]
---

# Pointwise

> `@Kit.Autograd.Rules.Pointwise`: gradient rule functions for the pointwise operations added to the tape.

## Purpose

Holds the rule bodies for the nine pointwise kinds: `SquareRoot`, `Sine`, `Cosine`, `ErrorFunction`, `Softplus`, `Absolute`, `Maximum`, `Minimum`, and `Choose`. [[Backward]] keeps the one `const` table keyed by `Op`, and each pointwise entry in that table names a function here. The table stays the single dispatch point, and the bodies are kept out of it.

## Interface

### Signatures

```pudu
export fn squareRootRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn sineRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn cosineRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn errorFunctionRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn softplusRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn absoluteRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn maximumRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn minimumRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
export fn chooseRule(tape: &Tape, node: &Node, grad: &Var) -> Result[(Tape, Array[Var]), KitError]
```

### Governance

- Each rule answers one gradient per node input, in input order, as [[Backward]] requires. The mask of `Choose` is the first input, and `chooseRule` answers a zero constant for it.
- A gradient for a broadcast operand is reduced to that operand's shape with `Structure.sumTo`, in `Maximum`, `Minimum`, and `Choose`.
- A rule never mutates the node or the tape. It threads the tape returned by each recorded operation.
- Rules take the node and the output gradient as explicit arguments. They do not take the `Request` type from [[Backward]], which would make [[Backward]] and this module depend on each other.
- Every factor is either a recorded operation from [[Smooth]], [[Arith]], or [[Select]], or a constant made with `Tapes.constant`. The constants are the sign of `Absolute` and the tie-aware weights of `Maximum` and `Minimum`.

### Linkage

- **Requires:** [[Tape]] (with its `Node` type), [[Smooth]], [[Select]], [[Arith]], [[Structure]], [[Create]], [[Elementwise]], [[Tensor]]
- **Consumed by:** [[Backward]] (the `RULES` table entries for the nine kinds)
- **Does not import:** [[Backward]]

The import graph has one direction. [[Backward]] depends on this module, and this module depends only on lower tiers. Ops sit in tier two and rules in tier three, the layer order that [[src/Kit/Autograd/_MOC]] declares.

## Algorithm

1. `squareRootRule` divides the gradient by twice the recorded output node.
2. `sineRule` and `cosineRule` multiply the gradient by the cosine or the sine of the input, with the sign of the cosine rule negated.
3. `errorFunctionRule` multiplies the gradient by `(2 / sqrt(pi))` times `exp(-x^2)`.
4. `softplusRule` multiplies the gradient by `sigmoid(x)`.
5. `absoluteRule` multiplies the gradient by the constant sign of the input, which is zero at zero.
6. `maximumRule` and `minimumRule` give each operand the gradient where it wins and half at a tie, then reduce each share to its operand's shape.
7. `chooseRule` selects the gradient for each branch and reduces it to the branch shape. The mask receives a zero constant.

## Negative Logic (Prohibited Paths)

- Do NOT place a rule body in [[Backward]]. The table in that module holds only references to these functions.
- Do NOT import [[Backward]] or its `Request` type here. That creates a cycle between the two modules.
- Do NOT write a rule with raw kernels or constant gradients.

## Edge Cases

- A `SquareRoot` rule at a zero output is infinite, which is the true slope. The rule does not mask it.
- A `Choose` rule where the mask is all true sends an exact zero gradient to the false branch.
- An `Absolute` rule at zero sends a zero gradient.

## Depth

DEPTH MODERATE. Nine short rule bodies and two shared helpers. Deletion test: the bodies would move into [[Backward]], which would then depend on the operation modules and on itself through the `Request` type.

## Grill Log

- **Q:** Why keep the nine rule bodies out of the `Backward` table?
  **A:** The table is the single dispatch point, and a body in it would make the table larger than its job. Putting the bodies in this module keeps each rule near its operation's documentation. **RESOLVED**
- **Q:** Why do the rules take the node and gradient as arguments instead of the `Request` type?
  **A:** `Request` is declared in [[Backward]], which must import these rules. Importing it back would form a cycle, and a cycle hides which module owns a fact. Passing the node and gradient keeps the dependency one-way. **RESOLVED**

## Referenced by

[[Backward]] · [[Smooth]] · [[Select]] · [[test/Kit/AutogradPointwiseTest]]
