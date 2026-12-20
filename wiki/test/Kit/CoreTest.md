---
type: module
path: "@root/test/Kit/CoreTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_score: 0.6
depth_status: DEEP
coupling: 6.0
interface_stability: 0.9
tags: [module, test, qualification, core]
aliases: [CoreTest, Kit.CoreTest]
---

# CoreTest

> /** @Test.Core.Suite: dtypes promote and round to their value sets, shapes validate and broadcast, errors render with stable codes, and seeded streams reproduce */

## Purpose

The foundation suite. It checks the core units (dtypes and precision, shapes, errors, validation rules, the seeded random stream, and memory accounting) against hand-computed expectations. Each group of facts is a fact record checked by a `Rules.schema`, so a failure names its rule code.

## Interface

### Signatures

```pudu
module Kit.CoreTest

type RoundingFacts = { f32: Float64, f16Third: Float64, f16Below: Float64, f16Overflow: Bool, bf16Tie: Float64, f16Tiny: Float64, f16Underflow: Float64, int8: Float64, uint8: Float64, int64: Float64, uint64: Float64, truth: Float64 }

type ShapeFacts = { broadcast: Array[Int], strides: Array[Int], incompatible: Bool, negative: Bool, oversized: Bool, axis: Int, outOfRange: Bool }

type DTypeFacts = { promoted: Dtypes.DType, parsed: Option[Dtypes.DType], width: Int, floating: Bool, integer: Bool }

type StreamFacts = { first: UInt64, second: UInt64, unit: Float64, replayed: Bool, bounded: Bool }

type MemoryFacts = { held: Int, peak: Int, allocations: Int, total: Int, lines: Int }

fn main() -> Int
```

The fact builders and their schemas (`roundingFacts`, `roundingSchema`, `shapeFacts`, `shapeSchema`, `dtypeFacts`, `dtypeSchema`, `streamFacts`, `streamSchema`, `memoryFacts`, `memorySchema`) are private to the unit. `near` is the private tolerance helper.

### Governance

- Expectations are hand-computed constants written in the rule text. No snapshot is recorded or updated.
- Every fact is checked by a rule with a named code (for example `F16Max`, `Broadcast`, `SplitMix`, `Held`, `Int64`, `UInt64`); the code appears in any failure.
- Failures are written to the error stream and the suite report decides the exit status.

### Linkage

- **Requires:** [[src/Kit/Core/Types/DType|DType]], [[src/Kit/Core/Numeric/Precision|Precision]], [[src/Kit/Core/Types/Shape|Shape]], [[src/Kit/Core/Errors/Error|Error]], [[src/Kit/Core/Validation/Rules|Rules]], [[src/Kit/Metrics/Accounting/Memory|Memory accounting]], [[src/Kit/Random/Sources/Stream|Random stream]].
- **Consumed by:** test runner for the package.

## Algorithm

1. Each builder computes one fact record from the units under test. Stream facts draw from a seeded stream and from a fresh stream with the same seed; a loop of 200 bounded draws checks range.
2. Each schema lists one `Rules.check` per field, with the expected value or predicate and a rule code.
3. `main` builds the error rendering check and a `Test.that` entry per schema, using `Rules.holds`, and one `Test.equals` for the rendered error text.
4. `Test.run` executes the suite. Each failure is written to the error stream. `Test.report` produces the final result.

Hand-computed expectations include: the nearest binary32 of 0.1; the nearest binary16 of one third; the largest finite binary16 and the overflow point; the smallest binary16 subnormal and the tie that rounds to zero; the seed-42 reference first and second draws; the unit draw tolerance of `1e-15`; the Int64 and UInt64 saturation values listed above; a memory total of 37 after two allocations and one release.

## Negative Logic (Prohibited Paths)

- Do NOT replace a hand-computed expectation with a value copied from the current output.
- Do NOT widen a float tolerance to make a failing check pass.
- Do NOT assert the fact records directly with a bare equality; each field goes through a named rule.
- Do NOT rely on the order of stream draws beyond the named reference values.

## Edge Cases

- A bounded draw of 7 must lie in `[0, 7)` on all 200 iterations; any miss sets `bounded` to false.
- Int64 and UInt64 saturation of `1e30` must answer 9223372036854774784 and 18446744073709549568 (rules `Int64` and `UInt64`), the largest binary64 values inside each range, not the one-above-range literal maxima.
- The overflow check uses the halfway point above the largest finite binary16, which must overflow.
- The incompatible-broadcast and out-of-range-axis checks require an `Err`, not a default shape.

## Depth

DEPTH 0.60 (DEEP). Removing it leaves the foundation units with no checks on rounding, broadcast or stream reproducibility.
Deletion test: each schema is the only place its expectation is written down.

## Grill Log

- **Q:** Why check fact records through schemas rather than direct assertions? **[RESOLVED]**
  **A:** Each failure then names the rule code that broke. _Rationale:_ a bare equality reports a value, not the rule it belongs to. _Rejected:_ one assertion per value without a rule name (loses the diagnostic).
- **Q:** Which tolerance applies to float comparisons? **[RESOLVED]**
  **A:** Only the named tolerance `1e-15` on the unit draw; rounding checks compare exact binary values. _Rationale:_ rounding is exact by definition, and a loose bound would hide a wrong rounding step. _Rejected:_ a shared loose tolerance for all floats.
- **Q:** Should expectations be snapshots? **[RESOLVED]**
  **A:** No. Expectations are hand-computed so a change in output is a visible decision. _Rejected:_ snapshots (a changed snapshot hides the semantic delta).
- **Q:** How is the suite verified to catch failures? **[RESOLVED]**
  **A:** Each rule must fail when its target is deliberately mutated. The verification pass runs those mutations and records which rule catches each. _Rejected:_ treating a green run as proof of coverage.

## Variants

Rejected shapes:

- One test function per unit with inline asserts: loses the rule codes.
- Golden-output files: the expectation lives outside the source where review cannot see it.

## Referenced by

[[test/Kit/_MOC|Test]] · [[src/Kit/Core/_MOC|Core]]
