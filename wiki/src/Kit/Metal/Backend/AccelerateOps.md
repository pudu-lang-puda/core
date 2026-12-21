---
type: module
path: "@root/src/Kit/Metal/Backend/AccelerateOps.pudu"
fidelity: Active
subsystem: "[[Hardware Backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, accelerate, backend, deep]
aliases: [AccelerateOps, Kit.Metal.Backend.AccelerateOps]
---

# AccelerateOps

> `@Kit.Metal.Backend.AccelerateOps`: vectorized Apple Accelerate binary64 kernels (`vdspSoftmaxF64`) over the native Metal/Accelerate C ABI.

## Purpose

Exposes exact binary64 `vDSP` + `vvexp` row-wise softmax without adding line bloat to [[Bridge]], keeping every `src/` module below 500 lines.

## Interface

```pudu
export fn vdspSoftmaxF64(input: &Lanes.Lanes, rows: Int, cols: Int) -> Result[Lanes.Lanes, KitError]
```

## Grill Log

- **Q:** Why place `vdspSoftmaxF64` in its own module instead of `Bridge.pudu`?
  **A:** `Bridge.pudu` sits at 489 lines; splitting Accelerate-specific vectorized kernels into `AccelerateOps` keeps both files strictly under 500 lines and preserves clean separation of concerns in the `Backend` tier.
