---
type: subsystem
layer: 4
units: [autograd]
tags: [subsystem, differentiation, autograd]
aliases: [Layer 4, Differentiation Layer]
---

# Differentiation

Layer 4. The autograd unit: a value-threaded tape, recorded operations, a keyed table of backward rules, reverse accumulation, composed stable functions, and numeric gradient checking.

## Tiers

Graph, Ops, Rules, Engine, Composite, Check, lowest first. Graph owns operations and the tape; Ops wrap kernels as recorded operations; Rules owns one dual-op rule per operation; Engine walks the tape; Composite builds normalized functions without new rules; Check compares against central differences.

## Key pages

- [[src/Kit/Autograd/Graph/Tape]] is the tape value and recording switch.
- [[src/Kit/Autograd/Graph/Op]] is the operation enum and metadata table.
- [[src/Kit/Autograd/Ops/Arith]] and [[src/Kit/Autograd/Ops/Structure]] record arithmetic and structural operations.
- [[src/Kit/Autograd/Rules/Backward]] maps every operation to its gradient rule.
- [[src/Kit/Autograd/Engine/Backward]] performs reverse accumulation and higher-order extension.
- [[src/Kit/Autograd/Composite/Functions]] provides stable normalization and activations.
- [[src/Kit/Autograd/Check/Gradcheck]] compares analytic gradients with central differences.

## Behaviour

Backward rules are recorded operations, so a second backward pass differentiates gradients again. Pausing the tape disables recording. Randomness, buffers, and module state live in `Kit.Nn`, above this unit.

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[subsystems/Neural primitives]]
