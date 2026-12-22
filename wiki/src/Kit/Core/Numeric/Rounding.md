---
type: module
path: "@root/src/Kit/Core/Numeric/Rounding.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, numeric, core, rounding, bulk]
aliases: [Rounding, bulk-rounding, roundLanes]
---

# Rounding

> `@Kit.Core.Numeric.Rounding`: whole lanes rounded onto a dtype's value set, with the same bits as [[Precision]] applied to each lane.

## Purpose

Tensors store every element as binary64 and round each write onto its dtype. Rounding one value at a time costs a call per element, which is far more than the arithmetic itself. This module rounds a whole set of lanes at once, as a few operations over all lanes, so the write path of a tensor costs a fixed number of passes rather than a call per element.

The module is a bulk form of [[Precision]]. It never decides a rounding rule of its own: the rule for each dtype comes from the mode in the format table, and the bulk form of each mode is held in a table of its own.

## Interface

### Signatures

```pudu
export fn roundLanes(lanes: &Lanes.Lanes, dtype: DType) -> Lanes.Lanes
```

### Tables

- `RULES` is a `const` factory table keyed by `Precision.Mode`. Its entries are the bulk forms of the four rules: `Exact`, `Floating`, `Whole`, and `Truth`.
- `SPLITS` is a `const` factory table keyed by `DType`. It holds the split constants of each floating dtype: Float16, BFloat16, Float32, and Complex64, where Complex64 uses the constants of its real part.

### Governance

- `roundLanes` returns the same bits as `Precision.round` for every lane, for all fifteen dtypes. The one permitted difference is that a signalling undefined value may come back as a quiet one. It is still undefined.
- Fewer than 32 lanes are rounded one at a time with `Precision.roundWith`. Below that size the fixed cost of a dozen or so lane operations is larger than the cost of a few scalar calls. From 32 lanes upward the whole-lane operations are used.
- The split constants are fixed by the binary formats they describe. Altering one changes stored results across the package.

### Linkage

- **Requires:** `Std.Lanes` (whole-lane arithmetic and selection), `Std.Math.Float` (exponent and bit facts), `Std.Option` (absent-case handling), [[Precision]] (the format table and the scalar rule), [[DType]] (the closed set of dtypes).
- **Consumed by:** [[src/Kit/Tensor/Storage/Tensor]] (`rounded` and `wrapRounded`), [[src/Kit/Tensor/Storage/Codec]] (`encode`), and [[test/Kit/BulkRoundingTest]].

## Algorithm

1. `roundLanes(lanes, dtype)` reads the mode of the dtype's format and looks it up in `RULES`. A mode with no entry returns the lanes unchanged.
2. Below 32 lanes the caller's lanes are rounded element by element with `Precision.roundWith`. The result is the same as the bulk path, and the threshold is a cost decision only.
3. `Exact` returns the lanes unchanged.
4. `Floating`:
   1. Read the magnitude of every lane and its largest value. A lane above the split limit is replaced by zero for the splitting step, and its result is set afterwards.
   2. Split each lane to the nearest value with the format's kept bits, using the product with `2^s + 1` and the difference `p - (p - x)`. This drops `s` bits to nearest without reading the exponent.
   3. Subnormal lanes, those below the smallest normal value, are rounded by one addition of the format's settle constant, which places the fixed subnormal quantum in the last bit. The sign of the lane is restored afterwards, so a negative value that underflows gives negative zero.
   4. Magnitudes above the largest finite value become signed infinity. Zero keeps its sign.
5. `Whole`:
   1. Undefined lanes become zero.
   2. Each lane is truncated toward zero.
   3. The result is clamped to the format's low and high bounds.
6. `Truth`: each lane becomes zero when it is zero and one otherwise. An undefined lane becomes one, as in [[Precision]].

## Negative Logic (Prohibited Paths)

- Do NOT round lanes one at a time in a tensor write once they reach the threshold. The bulk path is the form that is measured.
- Do NOT add another width to `SPLITS` without checking every tie of that width against its even neighbour.
- Do NOT add a dtype branch inside the bulk rules. The per-dtype facts are read from `SPLITS` and from the format table.
- Do NOT change the threshold without measuring both paths. The threshold is a cost boundary, not a rounding rule.

## Edge Cases

- Ties: values exactly halfway between two neighbours of the target value set go to the even neighbour, as they do in [[Precision]].
- Subnormals: values below the smallest normal value of the target are placed on the fixed subnormal quantum. A tiny value can round to zero.
- Range edges: a value that rounds to exactly the largest finite value plus half a quantum becomes infinity; values below that round to the largest finite value.
- Infinities and NaN in floating dtypes pass through as infinity or NaN. A signalling NaN may return as a quiet NaN.
- Whole and Truth modes: undefined lanes never reach the output in Int and Bool dtypes, since Whole maps them to zero and Truth maps them to one.
- Empty lanes return empty lanes.

## Depth

DEPTH DEEP. One public entry, two fixed tables, and four bulk rules that together match the scalar rule of [[Precision]] for every dtype. Deletion test: removing the module leaves each tensor write to call the scalar rule once per element, which is the cost this module removes.

## Grill Log

- **Q:** Why not round each element with the scalar rule?
  **A:** Each element costs a call and a frame, and the arithmetic of the rule is a few operations. Measured on an M1 with 262,144 float32 elements, the interpreted scalar path takes 2,589 ms and the bulk path 20 ms; the native build takes 36.5 ms and 6.0 ms. _Rationale:_ the cost of the write path becomes a fixed number of passes over the lanes. _Rejected:_ per-element rounding, which is the cost measured above. **RESOLVED**
- **Q:** How are ties sent to even without a step of their own?
  **A:** The splitting product `p = x * (2^s + 1)`, `p - (p - x)` already sends ties to the even neighbour for the three widths in `SPLITS` (float32, bfloat16, float16). Scaling by a power of two changes nothing. Between one and two, every tie of each width, with both its binary64 neighbours, was compared with the even neighbour: 25,165,824 values for float32, 384 for bfloat16, and 3,072 for float16, with none wrong. _Rationale:_ no exponent is read and no second pass runs. _Rejected:_ a tie correction pass, which is unnecessary for these widths. **RESOLVED**
- **Q:** Why a size threshold of 32 lanes?
  **A:** The bulk path has a fixed cost of a dozen or so lane operations, whatever the length. Below about 32 lanes that fixed cost is larger than the cost of rounding the few lanes one at a time with `Precision.roundWith`. _Rationale:_ small tensors take the path that is cheaper for them, and the results are the same. _Rejected:_ a single path for every length, which slows scalars and small tensors. **RESOLVED**
- **Q:** What happens to undefined values?
  **A:** Each mode keeps its own rule, as in [[Precision]]. In floating dtypes an undefined lane stays undefined, and a signalling one may return quiet. In Whole mode an undefined lane becomes zero, so integer tensors never hold NaN. In Truth mode an undefined lane becomes one. _Rationale:_ the bulk path must agree with the scalar rule on undefined values too, since tests compare them. _Rejected:_ a separate undefined handling pass, which would be a second rule to keep in step. **RESOLVED**

## Variants

- Rejected: a bulk rule per dtype. The modes cover every dtype, and the split constants are the only per-dtype facts, so one table per mode and one table of constants are enough.

## Referenced by

- [[src/Kit/Tensor/Storage/Tensor]]
- [[src/Kit/Tensor/Storage/Codec]]
- [[test/Kit/BulkRoundingTest]]
