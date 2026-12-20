---
type: adr
status: accepted
date: 2026-12-16
tags: [adr]
aliases: [ADR-0002, Binary64 Lanes]
---

# ADR-0002: Binary64 lane storage

## Context

Tensors declare a dtype that may be narrower than binary64, such as float32, float16, bfloat16, or an 8-bit integer. Storing each narrow dtype in its own native layout would require a kernel per storage format before any operation can be verified.

## Decision

Every tensor stores its elements as packed binary64 lanes. The declared dtype governs the value set. When a value is written into a narrower dtype, it is rounded onto that dtype's value set with round-half-even by [[src/Kit/Core/Numeric/Precision]]. Reads return binary64 lanes.

## Consequences

- One kernel set serves every dtype; the dtype is a property of rounding, not of layout.
- The stored value of a float32 tensor is always a binary32-representable binary64 value, which the fact tests check exactly.
- Memory use for narrow dtypes is larger than their native width. Compact storage is a later decision and would supersede this record.
- The CPU backend's lane width is a constant in [[src/Kit/Cpu/Constants/Limits]].

## Alternatives considered

- Native storage per dtype. Rejected for now: a kernel per format multiplies verification work before the foundation is stable.
- Truncation instead of round-half-even. Rejected: it biases accumulated results.

## Referenced by

- [[decisions/_MOC]]
- [[domain/Precision]]
- [[domain/Tensor]]
- [[subsystems/Hardware backends]]
- [[subsystems/Numerical primitives]]
