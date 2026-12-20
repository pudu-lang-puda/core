---
type: subsystem
layer: 2
units: [compute]
tags: [subsystem, execution]
aliases: [Layer 2, Compute Layer]
---

# Execution abstractions

Layer 2. The compute unit: the backend contract, capability negotiation, and the runtime that dispatches operations to backends.

## Tiers

Contracts, Dispatch, lowest first. Contracts holds the `Backend` trait, the `Capability` record, and the closed set of operation families. Dispatch holds the `Runtime`, the registry, and the selection function.

## Key pages

- [[src/Kit/Compute/Contracts/Backend]] is the seam; see [[seams/Backend]].
- [[src/Kit/Compute/Dispatch/Runtime]] registers backends and selects one per operation under the refusal policy.

## Behaviour

The runtime holds backends in preference order as dynamic backends. Selection requires a backend on the tensor's device that declares the operation and dtype. When none does, the runtime refuses. See [[decisions/ADR-0005-refuse-before-guess]].

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[seams/Backend]]
- [[subsystems/Hardware backends]]
