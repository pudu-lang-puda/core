---
type: test
path: "@root/test/Kit/CompareReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, kit, elementwise, compare]
---

# CompareReferenceTest

Qualification suite for the comparison kernels. Each of the six comparisons, and the choice that selects by a mask, equals the language's own operator over every pair of sixteen special values. The file holds one suite, `CompareReference`, whose cases run in memory. A case passes when a `Rules` schema accepts the collected facts.

## Principle

The language's operators are the reference. Every value of the sample is set against every value, so each pair is compared once in each position. Results are compared bit for bit, except that two NaN results are equal to each other.

## Sample

Both zeros, neighbours of one, the smallest subnormals, the largest subnormal and smallest normal values, the largest finite values of both signs, both infinities, NaN, and 3.5.

## Checks

| Group | Check |
| ----- | ----- |
| Comparisons | Equal, NotEqual, Less, LessEqual, Greater, and GreaterEqual of every pair equal the language's operator, including signed zeros, infinities, and NaN |
| Choice | A mask holding any non-zero value, NaN included, picks the first side, and a zero mask picks the second side, with signed zeros passing as zero |
| Shapes | Operands whose shapes do not broadcast are refused with `ShapeMismatch` |

## Scope

- The kernels are in [[src/Kit/Tensor/Ops/Elementwise]].
- The tensors are in [[src/Kit/Tensor/Storage/Tensor]].
- The dtypes are in [[src/Kit/Core/Types/DType]].

## Grill Log

- **Q:** Why compare every pair against the language's operators?
  **A:** The comparison kernels are built from a subtraction and sign tests, and the claim is that they answer the same as the operators the language defines. Every pair of the sample is checked, so each special case meets each other special case. _Rationale:_ the operator is the reference and no second rule is written. _Rejected:_ a hand-written reference table, which would restate the rules the kernels rely on. **RESOLVED**
- **Q:** Why does the sample include subnormals and the largest finite values?
  **A:** A difference of two close values is the only step that could lose order, so the inputs where it is smallest and largest are the ones to check. _Rationale:_ the subnormal and range-edge pairs are where an ordering error would appear. _Rejected:_ random values, which seldom produce those differences. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Elementwise]]
