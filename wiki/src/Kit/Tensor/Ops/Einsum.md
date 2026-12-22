---
type: module
path: "@root/src/Kit/Tensor/Ops/Einsum.pudu"
fidelity: Active
subsystem: "[[Tensor]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tensor, einsum, linalg, contraction]
aliases: [Einsum, einsum]
---

# Einsum

> `@Kit.Tensor.Ops.Einsum`: the sum of products named by axis letters, for any number of operands, evaluated as a chain of batched matrix products.

## Purpose

An equation such as `bij,bjk->bik` gives every axis of every operand one letter. The letters say which axes are multiplied, which are summed, and which axes the answer keeps. `einsum` reads one such equation and evaluates it. [[src/Kit/Tensor/Ops/LinalgAdv]] (`einsum2`) and [[src/Kit/Tensor/Ops/FinalCompat]] (`einsum`) both delegate here, so every two-operand contraction and every multi-operand chain has one evaluation path.

## Interface

### Signatures

```pudu
export fn einsum(equation: Str, operands: &Array[Tensor]) -> Fallible[Tensor]
```

### Governance

- The equation has at most one `->`. Each comma-separated group names one operand, and it holds one letter for each axis of that operand. A letter is an ASCII letter, `a` to `z` or `A` to `Z`. Any other symbol is refused with `InvalidArgument`.
- The number of groups must equal the number of operands, or the call is refused with `InvalidArgument`. An operand whose rank differs from its group's letter count is refused with `ShapeMismatch`.
- A letter that names two axes of one operand reads the diagonal of those axes. Both axes must have the same extent, or the call is refused with `ShapeMismatch`.
- A letter that occurs in two operands must have one extent in both. A difference is refused with `ShapeMismatch`. No extent is broadcast.
- Each axis letter of the answer must occur in some operand, and it may appear only once in the answer. Otherwise the call is refused with `InvalidArgument`.
- The answer's axes come in the order the answer names them.
- The module exports one function. Its `Term` and `Equation` records are private.

### Linkage

- **Requires:** `Kit.Core.Errors.Error`, `Kit.Core.Types.Shape`, `Kit.Tensor.Layout.View` (permute and reshape), `Kit.Tensor.Ops.CastsAndMeta` (strided view for diagonals), `Kit.Tensor.Ops.Linalg` (batched `matmul`), `Kit.Tensor.Ops.Reduce` (`Sum` along an axis), and `Kit.Tensor.Storage.Tensor`.
- **Consumed by:** [[src/Kit/Tensor/Ops/LinalgAdv]] (`einsum2`) and [[src/Kit/Tensor/Ops/FinalCompat]] (`einsum`).

## Algorithm

### Parsing

1. The equation is split at `->`. Without an arrow, the answer is implied.
2. Each group is trimmed and split into its letters. A letter outside the ASCII letters is refused.
3. With an explicit answer, each answer letter is checked: it must not repeat, and it must occur in at least one operand.
4. The implied answer lists, in the order `A` to `Z` and then `a` to `z`, the letters that occur exactly once across all groups. Capitals come before lowercase letters in that order. The result depends only on the letters, not on the order of the operands.

### Evaluation

1. Each operand is read as a term with one label per axis. A repeated letter is first reduced to its diagonal, with a strided view over the contiguous copy.
2. The first term is the running answer. For each later operand `i`:
   1. `needed` is the answer's letters plus the letters of every operand after `i`.
   2. Letters of operand `i` that are neither needed later nor kept by the running answer are summed first.
   3. The running answer and that reduced operand are joined by one batched matrix product. A letter that both sides share is a batch axis if it is needed, and a summed inner axis if it is not. Letters on one side only become the rows or the columns of the product.
   4. Letters no longer needed are summed away.
3. For the first operand, the same summation removes letters that nothing needs.
4. The answer is permuted into the order of its letters.

## Negative Logic (Prohibited Paths)

- Do NOT loop over every letter at once. The cost of such a loop is the product of the extents of all letters, whether or not two operands share them. The pairwise product visits only the axes of the two operands it joins. See the Grill Log.
- Do NOT broadcast an extent of one against a larger extent. See the Grill Log.
- Do NOT order the implied answer by the position of its letters in the operands. Its order depends on the letters alone.
- Do NOT accept an answer letter that is absent from every operand, or that repeats.

## Edge Cases

- `ij,jk` (no arrow) answers `ik`, the letters that occur once.
- `ij,ij->` with equal shapes answers a scalar, the sum of the elementwise product.
- `ii->i` answers the diagonal of a square operand. `ii->` answers its trace.
- `ij->z` is refused, because `z` occurs in no operand.
- `ij,jk->ik` with one operand is refused for the operand count.
- A letter with extents 2 and 3 in two operands is refused with `ShapeMismatch`.
- Non-letter symbols such as digits or spaces inside a group are refused with `InvalidArgument`.

## Accuracy Evidence

- [[test/Kit/LinearReferenceTest]] checks the products against independently computed values at relative tolerance `1e-12` of the largest reference value. It covers an ordinary product, transposed answers, batches, a diagonal, a trace, three operands, free summed axes, an implied answer, a shared kept axis, and an outer product.
- The same test checks the refusals: a letter with two extents, an answer letter from no operand, and an operand missing from the group list.

## Depth

DEPTH DEEP. One parser, one diagonal reader, and one pairwise step that composes a batched product, a summation, and a permutation. Deletion test: without this module, `LinalgAdv.einsum2` and `FinalCompat.einsum` would each need their own parser and product chain, and the two-operand special cases would drift apart.

## Grill Log

- **Q:** Why pairwise batched products and not one loop over all letters?
  **A:** A single loop over all letters costs the product of every letter's extent, including letters that two operands never share. A pairwise product costs only the work of the matrix product it performs, and it sums each letter as soon as no later operand needs it. Operands are joined two at a time, so the cost is that of the products, and each product maps onto the batched matrix kernel. _Rationale:_ the work is bounded by the products the equation actually needs, and the kernel that already exists does the arithmetic. _Rejected:_ one loop over all letters, which pays for every combination of letter values, whether or not an operand depends on it. **RESOLVED**
- **Q:** Why is the implied answer alphabetical, and why does it not depend on operand order?
  **A:** The implied answer is defined by the letters, not by the position of the operands. It keeps the letters that occur exactly once across all groups, and it lists them in a fixed order: `A` to `Z`, then `a` to `z`. Reordering the operands changes nothing, so `ij,jk` and `jk,ij` give the same answer. Capitals come first because that is the order of the letters in the fixed sequence. _Rationale:_ an equation with no arrow has one answer, whatever order its operands are written in. _Rejected:_ the order of first appearance, which would make the answer depend on how the operands are written. **RESOLVED**
- **Q:** Why is a letter with two extents refused and not broadcast?
  **A:** Broadcasting an extent of one against a larger extent would hide a mistake in the shapes. The caller wrote the same letter for two axes, so an extent of one on one side is a shape error, and the module refuses it. The check applies to every pair of different extents, not only to extents of one. _Rationale:_ a visible `ShapeMismatch` at the call instead of a silent result with the wrong axes. _Rejected:_ broadcasting, which would accept the mismatch and return values for a shape the caller did not write. **RESOLVED**

## Variants

- Rejected: one loop over all letters, as in the Grill Log.
- Rejected: an implied answer in operand order, as in the Grill Log.

## Referenced by

- [[src/Kit/Tensor/Ops/LinalgAdv]]
- [[src/Kit/Tensor/Ops/FinalCompat]]
- [[src/Kit/Tensor/_MOC]]
- [[test/Kit/LinearReferenceTest]]
