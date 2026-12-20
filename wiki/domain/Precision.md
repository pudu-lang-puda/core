---
type: domain
tags: [domain]
aliases: [Rounding, Value Set]
---

# Precision

- **Definition:** The rule that maps a binary64 value onto the set of values a narrower dtype can hold. The rounding mode is half-even.
- **Canonical name:** Precision. A format describes one dtype's mantissa width, minimum exponent, and overflow bounds.
- **Not:** Accuracy. Precision here is the value set; it says nothing about numerical error of an operation.
- **Rule:** Each dtype has one format in a `const` table. Values outside the format's range are handled by the format's own bounds, and the table is the authority for those bounds.
- **Implemented in:** [[src/Kit/Core/Numeric/Precision]]. Storage uses it on write; see [[decisions/ADR-0002-binary64-lane-storage]].

## Referenced by

- [[domain/_MOC]]
- [[domain/DType]]
- [[decisions/ADR-0002-binary64-lane-storage]]
