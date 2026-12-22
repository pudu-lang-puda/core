---
type: test
path: "@root/test/Kit/KernelReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, tensor, elementwise, kernels, nan]
aliases: [KernelReferenceTest, Test.Kit.KernelReferenceTest]
---

# KernelReferenceTest

> `@Test.Kit.KernelReferenceTest`: native kernels agree with their reference definitions on special values, including NaN.

## Purpose

[[Elementwise]] answers a native whole-buffer kernel where one exists and the scalar reference definition otherwise. The reference definitions are the oracle. This suite checks that every native kernel gives the same answer as its reference on the values where a fast path is most likely to diverge: NaN, both infinities, both zeros, a subnormal, and ordinary values.

## Contract

The input set is `NaN`, `+Inf`, `-Inf`, `0`, `-0`, the smallest subnormal `5e-324`, `1.5`, and `-2.25`. Two values agree when they are equal, or when both are NaN.

- **Unary:** every native unary kernel, `Negate`, `Absolute`, `SquareRoot`, `Floor`, and `Relu`, is applied to each of the eight values and compared with `referenceUnary`. Operations without a native kernel are not in this set.
- **Binary:** every native binary kernel, `Add`, `Subtract`, `Multiply`, `Divide`, `Maximum`, and `Minimum`, is applied to all 64 ordered pairs of the input set and compared with `referenceBinary`.

Each disagreement is a line naming the operation, both operands, the native answer, and the expected answer. The facts are `unary` and `binary`, each checked by a `Rules` schema with the codes `Unary` and `Binary`.

The suite checks agreement only. Pairs with a NaN operand therefore pass when the native kernel and the reference both return NaN, which is what the reference definitions of `Maximum`, `Minimum`, and `Relu` give. A native kernel that answered the other operand, or zero, would fail.

## Grill Log

- **Q:** Why test every pair from a small special-value set, and not random inputs?
  **A:** A fast path diverges from its reference at particular values, such as NaN, infinities, signed zeros, and subnormals. Random values rarely hit these, and a fixed set hits each of them in every pair. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Tensor/Ops/Elementwise]], [[src/Kit/Core/Types/DType]], [[src/Kit/Core/Validation/Rules]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Elementwise]]
