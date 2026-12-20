# `Kit.Metal`

**Layer 3 — Hardware Backends (Isolated, macOS)** · `Requires: core, tensor, compute`

> Apple Silicon Metal GPU backend with unified-memory buffer management and embedded MSL compute shaders.

## Execution Model

Zero-copy host/device sharing over 16 KiB-aligned unified memory pools, executing numerical parity-verified kernels (`elementwise`, `matmul`, `softmax`, `rms_norm`, `rope`) behind the common `Kit.Compute.Contracts.Backend` interface.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Options` | Metal threadgroup, unified-memory budget, and precision options |
| `Schemas` | `Options` | Boundary validation schemas for `MetalOptions` |
| `Shaders` | `Library` | Embedded Metal Shading Language (MSL) compute kernel library |
| `Backend` | `Metal` | `Backend` implementation for `Device.Metal` |
