---
type: module
path: "@root/src/Kit/Core/Types/DType.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, types, core, dtype]
aliases: [DType, element-types]
---

# DType

> `@Kit.Core.Types.DType`: element types, their widths, families, and interchange names.

## Purpose

Defines the closed set of tensor element types and answers every fact a consumer needs about one: canonical name, storage width, family, and the uppercase name used by the interchange header of checkpoint files. It also decides the result dtype of a mixed operation.

## Interface

### Signatures

```pudu
export type DType =
  | Bool
  | Int8
  | Int16
  | Int32
  | Int64
  | UInt8
  | UInt16
  | UInt32
  | UInt64
  | Float16
  | BFloat16
  | Float32
  | Float64
  | Complex64
  | Complex128

export type Family = Logical | Signed | Unsigned | Floating | Complex

export type Info = { name: Str, bytes: Int, family: Family, interchange: Str }

export const ALL: Array[DType] = [Bool, Int8, Int16, Int32, Int64, UInt8, UInt16, UInt32, UInt64, Float16, BFloat16, Float32, Float64, Complex64, Complex128]

export fn info(dtype: DType) -> Info
export fn name(dtype: DType) -> Str
export fn bytes(dtype: DType) -> Int
export fn isFloating(dtype: DType) -> Bool
export fn isInteger(dtype: DType) -> Bool
export fn fromInterchange(text: Str) -> Option[DType]
export fn fromName(text: Str) -> Option[DType]
export fn toFloating(dtype: DType) -> DType
export fn promote(left: DType, right: DType) -> DType
```

### Governance

- The dtype set is closed. A new dtype is a change to this enum, the `INFOS` table, the `RANKS` table, and `ALL`, made together.
- `ALL` lists dtypes in declaration order. Iteration-based lookups depend on that order.
- `isInteger` covers signed and unsigned families. Bool is a logical type and is not an integer.

### Linkage

- **Requires:** none.
- **Consumed by:** [[Precision]] (`@root/wiki/src/Kit/Core/Numeric/Precision.md`), which imports `DType` to key its format table.

## Algorithm

1. `info(dtype)` looks up `INFOS`. A miss returns an `unknown` record with zero width.
2. `promote(left, right)` returns `left` when the operands are equal.
3. Otherwise it reads each operand's rank from `RANKS` and returns the operand with the greater rank. On a tie, the left operand wins.
4. `fromName` and `fromInterchange` scan `ALL` in declaration order and return the first match as `Some`, else `None`.

## Negative Logic (Prohibited Paths)

- Do NOT derive promotion from storage width. Ranking puts every float above every integer regardless of width.
- Do NOT add a dtype to the enum without entries in `INFOS` and `RANKS`.
- Do NOT parse dtype names in callers. Use `fromName` or `fromInterchange`.
- Do NOT treat the `unknown` record as a valid dtype. It is returned only for a missing table entry.

## Edge Cases

- `promote(Float16, BFloat16)` is `Float16`. The result has the narrower exponent range, which can overflow values that the bfloat operand held.
- `promote(UInt8, Int8)` is `Int16`, `promote(UInt16, Int16)` is `Int32`, `promote(UInt32, Int32)` is `Int64`, and `promote(Int64, UInt64)` is `Float64`, preventing signedness saturation.
- `promote(Float64, Complex64)` is `Complex64`. The real part narrows to 32-bit precision.
- `promote(Bool, Bool)` returns `Bool`; `promote` of a logical with any numeric returns the numeric.

## Depth

DEPTH DEEP. Eleven-plus facts per dtype are reachable through five functions, and the promotion lattice is decided in one place. Deletion test: removing the module forces every unit to restate width and interchange tables.

## Grill Log

- **Q:** Should promotion rank by width?
  **A:** No. It ranks logical below integers below floats below complex, and wider above narrower inside each family. _Rationale:_ a float always carries the value domain of an integer, even a narrow float beside a wide integer. _Rejected:_ width ranking, where a 64-bit integer would beat a 16-bit float and lose fractional values. **RESOLVED**
- **Q:** Where does the bfloat16 rank sit relative to float16?
  **A:** Below. Ranks follow mantissa precision, so bfloat16 at seven bits ranks under float16 at ten. _Rationale:_ the promotion result should keep the operand with more significand bits. _Rejected:_ ranking by exponent range, which would promote mixed half-precision operands to the wider-exponent format. **RESOLVED**
- **Q:** Should lookups use a conditional chain or a table?
  **A:** A const table keyed by the enum, read with `get`, with a fallback record. _Rationale:_ one place to check completeness. _Rejected:_ a conditional chain over members. **RESOLVED**

## Variants

- Rejected: a numeric code per dtype with derived widths. Readers would need the code table to interpret every value, and the interchange name could not be stored beside the width.

## Referenced by

[[Precision]] · [[Rounding]] · [[src/Kit/Distributed/Process/Frame]]
