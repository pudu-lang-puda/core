---
type: module
unit: compute-metal
tier: Backend
module: Kit.Metal.Backend.Context
tags: [module, metal, context, async, residency]
---

# Kit.Metal.Backend.Context

Independent, thread-safe Metal execution contexts with device-resident tensor buffers, budget enforcement, and asynchronous command batching.

## Contract

- `MetalContext`: opaque generation-tagged context handle with its own Metal command queue, staging buffers, MPS cache, resident buffer table, and memory budget.
- `DeviceBuffer`: opaque generation-tagged device buffer handle owned by a `MetalContext`.
- `batchBegin` / `batchCommitWait`: records multiple GPU-to-GPU operations (`devMatmul`, `devBinary`, `devUnary`, `devSwiglu`, `devRmsNorm`, `devSoftmax`) into a single command buffer without intermediate host synchronization.

## Grill Log

- **Q:** Why separate `Context.pudu` from `Bridge.pudu`?
  **A:** Resolved — Keeping stateless/default-context FFI in `Bridge.pudu` and stateful context/batching/residency in `Context.pudu` keeps both files under 500 lines and separates concerns cleanly.

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Bridge]]
- [[src/Kit/Compute/Memory/Residency]]
