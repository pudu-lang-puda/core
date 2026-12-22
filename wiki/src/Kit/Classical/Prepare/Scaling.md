---
type: module
path: "@root/src/Kit/Classical/Prepare/Scaling.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, prepare, scaling]
aliases: [Scaling, Kit.Classical.Prepare.Scaling]
---

# Scaling

> `@Kit.Classical.Prepare.Scaling`: per-column centring and scaling, fitted once and applied to any rows.

## Purpose

Scales columns to a common range before a distance or a gradient step. The fit reads one tensor. The same fit then maps training rows and test rows, so the test rows never change the fit.

## Interface

### Signatures

```pudu
export type ScalingKind = Standard | MinMax
export type Scaling = { shift: Array[Float64], spread: Array[Float64] }

export fn fitScaling(kind: ScalingKind, features: &Tensor) -> Fallible[Scaling]
export fn applyScaling(scaling: &Scaling, features: &Tensor) -> Fallible[Tensor]
export fn invertScaling(scaling: &Scaling, features: &Tensor) -> Fallible[Tensor]
```

### Governance

- `Standard` takes the column mean as the shift and the population standard deviation as the spread. The deviation divides by the row count, not by the row count minus one.
- `MinMax` takes the column minimum as the shift and the range, maximum minus minimum, as the spread.
- A private constant table holds the shift and spread rule of each kind. Each rule is looked up by kind, not re-derived per call.
- A column whose spread is zero gets spread one. A constant column therefore maps to zero, and no division by zero happens.
- `applyScaling` answers `(value - shift) / spread` per column. `invertScaling` answers `value * spread + shift`.
- `fitScaling` refuses a tensor whose rank is not two, or that has no row or no column, with `ShapeMismatch`. It refuses a value that is not finite with `InvalidArgument`.
- `applyScaling` and `invertScaling` refuse an input whose width differs from the fitted width with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (the matrix checks), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Selection/Search]] (through a trainer). A trainer fits the scaling on its training rows only.

## Algorithm

1. `fitScaling` runs `matrixOf` on the features, then reads the shift and spread rule for the kind.
2. For each column it computes the shift and the spread.
3. Every spread equal to zero is replaced by one.
4. `applyScaling` checks the width, then maps each value. `invertScaling` reverses the map.

## Negative Logic (Prohibited Paths)

- Do NOT fit the scaling on rows that will be tested. The fit uses training rows only. The search module enforces this by calling the scaling inside the trainer.
- Do NOT divide by a zero spread. A constant column is mapped to zero instead.

## Edge Cases

- A single row gives spread one for every column, and every value maps to zero.
- A constant column of any value maps to zero under both kinds.

## Depth

DEPTH MODERATE. Three functions over one record and one private rule table. Deletion test: the constant-column rule would be repeated by every caller, and a caller could forget it.

## Grill Log

- **Q:** Why is the population standard deviation used and not the sample one?
  **A:** The scaling only maps the fitted rows. It does not estimate a wider population. _Rejected:_ the sample standard deviation, which would differ from the usual definition of a z-score. **RESOLVED**
- **Q:** Why is a constant column given spread one?
  **A:** The column carries no information, so it maps to zero. Spread one avoids a division by zero without a special case in every caller. _Rejected:_ refusing constant columns, which would stop valid tables. **RESOLVED**
- **Q:** Why is the kind's rule kept in a table?
  **A:** The kind is a closed sum type. The table keeps its facts in one place, as the unit's conventions require. _Rejected:_ a match that re-derives the rule on each call. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Selection/Search]]
- [[test/Kit/ClassicalTest]]
