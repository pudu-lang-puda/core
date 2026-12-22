---
type: test
path: "@root/test/Kit/ProductReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, kit, linalg, product, platform]
---

# ProductReferenceTest

Qualification suite for matrix products. `matmul`, `matmulT`, batched products, and broadcast products equal a plain ordered sum of their products over shapes from one by one to 40 wide. Infinities and undefined values land in the same cells as in the ordered sum. Mismatched lane counts and zero extents answer `None`, and the lane forms and the routine agree. The file holds one suite, `ProductReference`, whose cases run in memory. A case passes when a `Rules` schema accepts the collected facts.

## Principle

The reference is the ordered sum: each cell adds its products one term after another, from the first inner index to the last. The routine may sum in another order, so cells are compared at a relative tolerance of `1e-12`, and a cell that is infinite or undefined must be infinite or undefined in the same way. Where the host has no routine, the test still runs and checks the lane forms against the same reference.

## Checks

| Group | Check |
| ----- | ----- |
| Shapes | `matmul` of each shape from `[1, 1, 1]` to `[33, 35, 34]`, including vectors, both sides of the 32-wide inner threshold, and widths off every power of two, equals the ordered sum |
| Transposed | `matmulT` of the same shapes equals the ordered sum of the product with the right operand turned |
| Batched | Products over leading batch axes equal the ordered sum batch by batch, and batches are joined in order |
| Broadcast | A left operand broadcast over a larger batch of right operands gives the ordered sum for each batch |
| Non-finite | An infinity and an undefined value placed in one row and one column of an operand land in the same result cells as in the ordered sum |
| Refusals | Mismatched lane counts and a zero extent answer `None` from `multiply` |
| Agreement | Where the host has the routine, its cells agree with the lane forms within the tolerance, and the lane forms match the ordered sum exactly for the shapes below the threshold |

## Scope

- The routine is in [[src/Kit/Core/Platform/Products]].
- The products are in [[src/Kit/Tensor/Ops/Linalg]].
- The tensors are in [[src/Kit/Tensor/Storage/Tensor]].

## Grill Log

- **Q:** Why compare against an ordered sum rather than the routine's own answer?
  **A:** The routine is the thing under test on hosts that have it, and a reference from the same routine would share its faults. The ordered sum is written out term by term in the test. _Rationale:_ the claim is that the products equal the sum of their terms, which the ordered sum states directly. _Rejected:_ the routine as its own reference. **RESOLVED**
- **Q:** Why a relative tolerance, when the routine may sum in another order?
  **A:** Changing the order of a sum changes its last bits, so exact equality would fail on a correct result. Infinite and undefined cells are not tolerance cases, so they are checked for their kind instead. _Rationale:_ the tolerance bounds the difference the order can cause. _Rejected:_ exact bit equality, which fails on a correct but differently ordered sum. **RESOLVED**
- **Q:** Why include shapes on both sides of the 32-wide threshold and off every power of two?
  **A:** The lane forms choose a kernel by shape, and the routine's blocking depends on width. A shape near each boundary exercises the choice that differs. _Rationale:_ each kernel path is reached at its edge. _Rejected:_ square shapes of one size, which reach one path only. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Core/Platform/Products]]
- [[src/Kit/Tensor/Ops/Linalg]]
