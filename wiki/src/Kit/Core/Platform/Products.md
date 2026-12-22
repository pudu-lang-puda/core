---
type: module
path: "@root/src/Kit/Core/Platform/Products.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, core, platform, products, matrix]
aliases: [Products, Kit.Core.Platform.Products]
---

# Products

> /** @Kit.Core.Platform.Products — dense matrix products by the operating system's own routine */

## Purpose

Multiplies two row-major dense matrices with the routine the operating system provides for that work. The routine reads both operands where they lie and drives the processor's matrix unit, so a large product runs far faster than the lane forms in [[src/Kit/Tensor/Ops/Linalg]]. The module is the only place in the core that calls the routine. It answers nothing on a host without it, and the caller then computes the product itself.

## Interface

### Signatures

```pudu
export type Extents = { rows: Int, inner: Int, columns: Int, turned: Bool }

export fn multiply(left: &Lanes.Lanes, right: &Lanes.Lanes, by: &Extents) -> Option[Lanes.Lanes]
```

### Fields of Extents

- `rows` is the number of rows of the left matrix and of the result.
- `inner` is the number of columns of the left matrix, which the right matrix is summed over.
- `columns` is the number of columns of the result.
- `turned` says whether the right matrix is stored `[columns, inner]`, so the routine reads it transposed without a copy.

### Governance

- `multiply` returns lanes of the `[rows, columns]` product, row-major, or `None`. It never returns a partial result.
- Both operands are lent to the routine without a copy, and the result is written into storage the module allocates and the caller owns.
- The foreign declaration is the only foreign call in the core. It is bound to the routine of the host platform and is reached only through `multiply`.
- A `None` answer means the caller must compute the product. It is not an error.

### Linkage

- **Requires:** `Std.Darwin` (host check for the routine), `Std.Lanes` (counts, byte views, conversion), `Std.Sys.Native` (32-bit conversion of extents)
- **Consumed by:** [[src/Kit/Tensor/Ops/Linalg]] (`matmul` and `matmulT`)

## Algorithm

1. `multiply` refuses an extent that is zero or above 32 bits (`fits`), and any host without the routine. Each refusal answers `None` before any foreign call.
2. The lane counts are checked against the extents: the left count must equal `rows * inner` and the right count `inner * columns`. A mismatch answers `None`.
3. The extents are converted to 32-bit values. The routine is called with row-major order, both operands as stored, and the right operand read turned when `turned` is set. The leading dimensions are the row lengths of the stored matrices.
4. The result buffer holds `rows * columns` cells, all zero before the call, and is written by the routine.
5. The result is returned as lanes.

Because the counts are checked in step 2, the routine never reads past the end of an operand or writes past the end of the result.

## Negative Logic (Prohibited Paths)

- Do NOT call the routine without checking the lane counts against the extents. The routine trusts its sizes.
- Do NOT return a partial or zero-filled result when the host lacks the routine. Answer `None`.
- Do NOT check the host once and keep the answer in a constant. See the Grill Log.
- Do NOT copy an operand before the call. Both are lent as they are.

## Edge Cases

- An extent of zero answers `None`, and so does an extent above 2147483647.
- Lane counts that do not match the extents answer `None`.
- A product that overflows binary64 gives infinity in the routine where the ordered sum is undefined.
- Infinities, undefined values, signed zeros, and subnormals propagate through the routine as they do through the ordered sum, in the same cells.

## Depth

DEPTH status DEEP. One public entry and one extent record. The module hides the host check, the 32-bit conversions, the count checks, and the foreign call behind a single optional result. Deletion test: removing the module leaves each caller to repeat the checks and the foreign binding, and a missed count check would let the routine read past an operand.

## Grill Log

- **Q:** Why is the product in the core unit rather than in a backend unit?
  **A:** Every tensor product benefits, including those that never choose a backend, and the routine needs no library of the project's own. A backend unit would make the fast path available only to callers that selected that backend. _Rationale:_ the default product on a host with the routine is the fast one. _Rejected:_ a backend unit, which would hide the routine behind a selection most callers never make. **RESOLVED**
- **Q:** Can a product from the routine differ from the ordered sum?
  **A:** Yes, in the last bits. The routine chooses its own order of summation and rounds a product and its addition once, while the ordered sum rounds each step. Checked against the ordered sum on 498,109 cells with infinities, undefined values, signed zeros, and subnormals sprinkled in, every cell agreed within 1e-13 relative. Only a product that overflows binary64 can differ in kind, giving infinity where the ordered sum is undefined. _Rationale:_ the difference is bounded by the rounding of the sum, and no observed cell differed in kind. _Rejected:_ forcing the ordered sum on every host, which gives up the routine's speed. **RESOLVED**
- **Q:** Why ask the host on every call rather than once?
  **A:** A constant answer is folded by the compiler, so it could not reach the system's own answer at run time. The question costs far less than a product, so asking on every call is cheap relative to the work it guards. _Rationale:_ the answer is always the host's current answer. _Rejected:_ a constant set once, which the compiler folds. **RESOLVED**

## Referenced by

- [[src/Kit/Tensor/Ops/Linalg]]
- [[test/Kit/ProductReferenceTest]]
