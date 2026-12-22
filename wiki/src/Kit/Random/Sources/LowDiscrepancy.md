---
type: module
path: "@root/src/Kit/Random/Sources/LowDiscrepancy.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, random, sources, sobol, low-discrepancy]
aliases: [LowDiscrepancy, sobol-directions]
---

# LowDiscrepancy

> `@Kit.Random.Sources.LowDiscrepancy`: Sobol direction numbers for up to sixteen dimensions and the coordinate of any point in the sequence.

## Purpose

Supplies the direction table of the Sobol sequence. Sobol points fill the unit cube more evenly than independent draws, so they suit sampling where coverage matters. The engine that uses this table is `Kit.Tensor.Ops.TensorMeta`, and the public sequence is `Kit.Tensor.Ops.Spectral3d.sobolSequence`.

## Interface

### Signatures

```pudu
export const COORDINATE_BITS: Int = 30
export const MAX_DIMENSION: Int = 16

export fn directions(dimension: Int) -> Array[UInt64]
export fn coordinate(table: &Array[UInt64], index: Int, shift: UInt64) -> Float64
```

### Governance

- `COORDINATE_BITS` is thirty. Each coordinate is a multiple of `2^-30`, and the scale of one step is `STEP`, `2^-30`.
- `MAX_DIMENSION` is sixteen. Dimensions `0` to `15` have a direction table.
- The table `GENERATORS` holds one entry for each dimension after the first. Each entry is a primitive polynomial over two elements, given by its degree and inner coefficients, and the odd starting numbers of its recurrence. The numbers are a searched table, not a formula. Equal starting numbers would repeat one dimension in another.
- Changing a value in `GENERATORS` changes the coordinates of that dimension, and every point that uses it.

### Linkage

- **Requires:** `Std.Math.Float` (imported as `F`) and `Std.Option`. The module imports no `Kit` module.
- **Consumed by:** `Kit.Tensor.Ops.TensorMeta`, which builds the engine that `sobolSequence` draws from.

## Algorithm

1. `directions(0)`: the plain binary digits. Column `bit` holds `2^(29 - bit)`, so the first dimension is the van der Corput sequence.
2. `directions(d)` for `d` from `1` to `15`:
   1. Read the generator `GENERATORS[d - 1]`, whose degree is the length of its starting numbers.
   2. Place each starting number `m` at column `bit` as `m << (29 - bit)`.
   3. For each later column, take the column `degree` places back, xor it with itself shifted right by the degree, and xor in every earlier column whose coefficient bit is set. The inner coefficient selects which earlier columns apply.
3. `coordinate(table, index, shift)`: take the Gray code of `index`, which is `index xor (index >> 1)`. For each set bit `b` of that code, xor `table[b]` into the running value. Start from `shift`. Convert the result to an integer and multiply by `STEP`.

## Negative Logic (Prohibited Paths)

- Do NOT read `directions` past dimension sixteen. The function does not check its argument; the caller must, and `sobolEngine` does.
- Do NOT change a starting number without checking that its dimension stays distinct from the others.
- Do NOT use the coordinate of index zero as a sample. Index zero is the origin before any shift.

## Edge Cases

- A coordinate for index zero is the shift alone, scaled by `STEP`. With no shift it is exactly zero.
- A Gray code wider than `COORDINATE_BITS` stops at that many bits, so higher bits do not contribute.
- The first dimension has no generator entry, and its directions are the plain binary digits.

## Depth

DEPTH DEEP. One direction table, one recurrence that builds it, and one coordinate read over it. Deletion test: removing the module removes the only source of Sobol directions, and the Sobol engine would have no direction numbers to draw from.

## Grill Log

- **Q:** Why a searched table for the direction numbers, rather than a formula?
  **A:** Each dimension's starting numbers decide how evenly pairs of dimensions fill their square. A formula would not give distinct, well-spread dimensions for all sixteen. _Rationale:_ the quality of the points depends on the particular numbers, and a table records them exactly. _Rejected:_ a generated formula, which would not guarantee distinct dimensions. **RESOLVED**
- **Q:** Why thirty bits per coordinate?
  **A:** Thirty bits give a step of `2^-30`, which is fine enough for the points and small enough that every coordinate is an exact binary fraction below one. _Rationale:_ a fixed precision keeps the points reproducible. _Rejected:_ the full binary64 significand, which would need a different conversion for each coordinate. **RESOLVED**
- **Q:** Why does `coordinate` use the Gray code of the index?
  **A:** The Gray code changes one bit per step, so each new point needs one xor per set bit and no recomputation from the start. _Rationale:_ the standard Sobol construction, with the same points in the same order. _Rejected:_ the plain binary index, which would xor more columns per point. **RESOLVED**
- **Q:** Where is the dimension bound checked?
  **A:** In `Kit.Tensor.Ops.TensorMeta.sobolEngine`, which refuses a dimension outside `1..=16`. This module does not check it. _Rationale:_ one check at the public boundary, and a table lookup that stays cheap. _Rejected:_ checking inside `directions`, which every caller would pay for. **RESOLVED**

## Variants

- Rejected: a scrambled table generated per call. The table is fixed so the same index yields the same point in every release.

## Referenced by

- [[src/Kit/Random/_MOC]]
- [[src/Kit/Tensor/Ops/TensorMeta]]
