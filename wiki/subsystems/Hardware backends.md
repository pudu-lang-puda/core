---
type: subsystem
layer: 3
units: [compute-cpu, compute-metal]
isolated: true
tags: [subsystem, backends]
aliases: [Layer 3, Backends]
---

# Hardware backends

Layer 3. Isolated: a backend unit depends on the contract and the tensor layers below it, never on another backend. Collaboration happens through the runtime.

## Units

| Unit | Module | Status | Platform |
| --- | --- | --- | --- |
| compute-cpu | `Kit.Cpu` | active | any |
| compute-metal | `Kit.Metal` | planned | macos |

## CPU tiers

Constants, Config, Backend, lowest first. Config holds the options record and its validator; Constants holds the lane width and the worker bounds; Backend holds the adapter.

## Key pages

- [[src/Kit/Cpu/Backend/Cpu]] is the adapter; it implements the `Backend` contract.
- [[src/Kit/Cpu/Config/Options]] holds the options and the validator, using [[seams/Validation]].
- [[src/Kit/Cpu/Constants/Limits]] holds the lane width of 2 and the worker bounds from 1 to 256.

## Planned

The Metal backend is reserved in the manifest with platform `macos`. It gains no source until its unit is marked active, which the dependency gate enforces.

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[seams/Backend]]
- [[decisions/ADR-0002-binary64-lane-storage]]
