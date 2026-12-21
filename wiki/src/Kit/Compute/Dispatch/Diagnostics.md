---
type: module
unit: compute
tier: Dispatch
module: Kit.Compute.Dispatch.Diagnostics
tags: [module, compute, dispatch, diagnostics]
---

# Kit.Compute.Dispatch.Diagnostics

Structured dispatch telemetry, fallback auditing, and strict-hardware execution policies.

## Contract

- `DispatchPolicy`: `AllowFallback | StrictHardware`.
- `DispatchRecord`: records operation name, execution path, device, dtype, whether fallback occurred, and reason.
- `DispatchReport`: aggregates counts by GPU, Accelerate, CPU, and fallback events for qualification reports.

## Grill Log

- **Q:** How does a qualification suite verify an operation did not silently fall back to CPU?
  **A:** Resolved — `DispatchReport.fallbackOps` and `hasFallbacks` expose every fallback event explicitly, and `StrictHardware` rejects unsupported paths.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Compute/Contracts/Precision]]
