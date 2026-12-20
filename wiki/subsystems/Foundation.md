---
type: subsystem
layer: 0
units: [core, random, metrics]
tags: [subsystem, foundation]
aliases: [Layer 0, Foundation Layer]
---

# Foundation

Layer 0. The units every other unit builds on. They depend on nothing inside the package except, for `random` and `metrics`, the `core` unit.

## Units

| Unit | Module | Responsibility |
| --- | --- | --- |
| core | `Kit.Core` | Constants, errors, validation rules, dtypes, shapes, devices, and precision. |
| random | `Kit.Random` | Seeded SplitMix64 streams that reproduce on every platform. |
| metrics | `Kit.Metrics` | Memory accounting by category: held bytes, peak, allocations, and refusals. |

## Core tiers

Constants, Errors, Validation, Types, Platform, Numeric, lowest first. The validation tier depends on the constants and errors tiers and never the reverse.

## Key pages

- [[src/Kit/Core/Errors/Error]] defines the single error value, `KitError`, and the stable codes.
- [[src/Kit/Core/Types/DType]] and [[src/Kit/Core/Types/Shape]] carry the dtype and shape facts.
- [[src/Kit/Random/Sources/Stream]] is the reproducible stream.
- [[src/Kit/Metrics/Accounting/Memory]] is the category accounting.

## Interfaces

Foundation exports values and pure functions. It holds no global mutable state. An account, a stream, or a validator is passed in and returned.

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[domain/DType]]
- [[domain/Shape]]
- [[domain/Device]]
- [[domain/Precision]]
- [[seams/Validation]]
