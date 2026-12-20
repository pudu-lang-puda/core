---
type: seam
capacity: BACKBONE
lifecycle: BACKBONE
tags: [seam, backbone]
aliases: [Compute Backend, Backend Trait]
---

# Backend (seam)

## Classification

BACKBONE. Every operation the package performs is dispatched through this seam, so a change to it affects every backend.

## Contract

The contract is the trait `Backend` in [[src/Kit/Compute/Contracts/Backend]]. It names operations by family and moves tensors in and out:

- `capability` reports what the backend can do.
- `binary`, `unary`, `compare`, `reduce`, `matmul`, and `softmax` run operation families on tensors.
- `upload` and `download` move a tensor to and from the backend's storage.

The contract never names a concrete backend. A backend unit depends on the compute unit; backends never depend on each other.

## Capability report

A backend answers `capability` with a `Capability` record: its name, its device, whether it is available, the dtypes it accepts, the operation families it supports, and its vector width. The runtime answers `capabilities` by collecting these records from every registered backend. The entry unit exposes that report as `Kit.capabilities()`.

## Adapters

| Adapter | Unit | Device | Status | Notes |
| --- | --- | --- | --- | --- |
| CPU | [[src/Kit/Cpu/Backend/Cpu]] | CPU 0 | active | Packed binary64 lanes. Worker count is bounded by the options validator. |
| Metal | `Kit.Metal` (planned) | GPU, macOS | planned | Not yet present; the unit is reserved in the manifest and must not gain source before it is active. |

## Dispatch and refusal policy

The runtime in [[src/Kit/Compute/Dispatch/Runtime]] holds backends in preference order. For each operation it selects a backend on the tensor's device that declares support for the operation and the dtype.

- The fallback policy is refusal. When no backend accepts, the runtime returns an error of the unsupported-operation or unsupported-dtype kind with a message that names the operation, the dtype, and the place. It does not substitute another device or a slower path.
- A backend that is registered but unavailable is reported in the capability report and is never selected.
- The rule is recorded in [[decisions/ADR-0005-refuse-before-guess]].

## Health

- Interface violations: none. Every adapter implements every member.
- The CPU adapter is exercised by the tensor test suite in [[test/Kit/TensorTest]].

## Referenced by

- [[seams/_MOC]]
- [[domain/Device]]
- [[domain/Tensor]]
- [[architecture/LAYERS]]
- [[decisions/ADR-0005-refuse-before-guess]]
- [[subsystems/Hardware backends]]
- [[subsystems/Execution abstractions]]
