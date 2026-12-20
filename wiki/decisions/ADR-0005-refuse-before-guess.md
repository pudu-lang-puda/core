---
type: adr
status: accepted
date: 2026-12-16
tags: [adr]
aliases: [ADR-0005, Refuse Before Guess]
---

# ADR-0005: Refuse before guess

## Context

A tensor operation may be requested on a device, dtype, or operation family that no registered backend declares. A runtime could substitute another device, cast the dtype, or run a slower generic path. Each substitution hides a difference in results or cost from the caller.

## Decision

The runtime in [[src/Kit/Compute/Dispatch/Runtime]] selects only a backend that declares the operation and dtype on the tensor's device. When none does, it returns an error of the unsupported kind with a message naming the operation, dtype, and place. The default runtime created by [[src/Kit]] uses this refusal policy.

## Consequences

- A caller sees exactly what is unsupported. Results never change silently with the host.
- Adding support is an explicit change to a backend's capability report.
- A backend that is registered but unavailable is reported and never selected.

## Alternatives considered

- Fall back to the reference kernels. Rejected: it hides unsupported acceleration as slow correct work, and the cost is invisible.
- Cast to a supported dtype. Rejected: a silent cast changes values.

## Referenced by

- [[decisions/_MOC]]
- [[seams/Backend]]
- [[subsystems/Execution abstractions]]
- [[domain/Device]]
