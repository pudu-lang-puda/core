---
type: module
unit: compute-metal
tier: Backend
module: Kit.Metal.Backend.Context
tags: [module, metal, context, async, residency]
---

# Kit.Metal.Backend.Context

Independent, thread-safe Metal execution contexts with device-resident tensor buffers, budget enforcement, and asynchronous command batching.

## Interface

```pudu
/// opaque handle to an isolated Metal execution context
export type MetalContext = { handle: Int, budgetBytes: Int } derives Show, Ord, Encode, Decode
/// opaque generation-tagged GPU-resident tensor buffer
export type DeviceBuffer = { handle: Int, ctxHandle: Int, rows: Int, cols: Int, fp16: Bool, dtype: DType } derives Show, Ord, Encode, Decode
/// live memory and dispatch counters for a `MetalContext`
export type ContextStats = {
  residentBytes: Int,
  peakResidentBytes: Int,
  gpuOps: Int,
  amxOps: Int,
  batchCount: Int
} derives Show, Ord, Encode, Decode
/// Creates a new isolated `MetalContext` with its own command queue, staging buffers, and resident byte budget.
export fn create(budgetBytes: Int) -> Fallible[MetalContext]
/// Destroys `ctx`, releasing its command queue, staging memory, and all resident GPU buffers.
export fn destroy(ctx: &MetalContext) -> Fallible[()]
/// Queries live resident memory and operator dispatch counters from `ctx`.
export fn stats(ctx: &MetalContext) -> ContextStats
/// Uploads a 2D (or flattened 1D `[1, cols]`) tensor into a persistent GPU-resident buffer owned by `ctx`.
export fn uploadTensor(ctx: &MetalContext, tensor: &Tensor, fp16: Bool) -> Fallible[DeviceBuffer]
/// Allocates an empty zero-initialized GPU-resident buffer `[rows, cols]` inside `ctx` for intermediate results.
export fn allocBuffer(ctx: &MetalContext, rows: Int, cols: Int, fp16: Bool) -> Fallible[DeviceBuffer]
/// Submits the work an open batch recorded, then downloads `buf` back to a Pudu `Tensor`. The batch stays open.
export fn downloadTensor(ctx: &MetalContext, buf: &DeviceBuffer) -> Fallible[Tensor]
/// Releases `buf` from `ctx`, reclaiming its GPU memory and invalidating its generation-tagged handle.
export fn releaseBuffer(ctx: &MetalContext, buf: &DeviceBuffer) -> Fallible[()]
/// Begins an asynchronous GPU command batch in `ctx`; subsequent `dev*` calls encode into one command buffer.
export fn batchBegin(ctx: &MetalContext) -> Fallible[()]
/// Commits all queued GPU commands in `ctx` and waits once for completion.
export fn batchCommitWait(ctx: &MetalContext) -> Fallible[()]
/// Encodes GPU-to-GPU matrix multiplication `a @ b` (or `a @ b^T` when `transposeB`) into `out`.
export fn devMatmul(ctx: &MetalContext, a: &DeviceBuffer, b: &DeviceBuffer, out: &DeviceBuffer, transposeB: Bool) -> Fallible[()]
/// Encodes GPU-to-GPU elementwise binary op (`0=add..5=min`) on FP32 buffers.
export fn devBinary(ctx: &MetalContext, opCode: Int, a: &DeviceBuffer, b: &DeviceBuffer, out: &DeviceBuffer) -> Fallible[()]
/// Encodes GPU-to-GPU elementwise unary op (`0=neg..8=gelu`) on FP32 buffers.
export fn devUnary(ctx: &MetalContext, opCode: Int, a: &DeviceBuffer, out: &DeviceBuffer) -> Fallible[()]
/// Encodes GPU-to-GPU fused SwiGLU `silu(gate) * up` on FP32 buffers.
export fn devSwiglu(ctx: &MetalContext, gate: &DeviceBuffer, up: &DeviceBuffer, out: &DeviceBuffer) -> Fallible[()]
/// Encodes GPU-to-GPU fused row-wise RMSNorm on FP32 buffers.
export fn devRmsNorm(ctx: &MetalContext, x: &DeviceBuffer, w: &DeviceBuffer, out: &DeviceBuffer, eps: Float64) -> Fallible[()]
/// Encodes GPU-to-GPU row-wise softmax on FP32 buffers.
export fn devSoftmax(ctx: &MetalContext, x: &DeviceBuffer, out: &DeviceBuffer) -> Fallible[()]
/// Streams a raw BF16 tensor directly from a checkpoint file into a resident GPU buffer without host FP64 expansion.
export fn loadBf16File(ctx: &MetalContext, path: Str, byteOffset: Int, rows: Int, cols: Int, fp16: Bool) -> Fallible[DeviceBuffer]
/// Reads one row from a resident GPU embedding table into a `[1, cols]` tensor, after submitting the work an open batch recorded.
export fn gatherRow(ctx: &MetalContext, buf: &DeviceBuffer, rowIdx: Int) -> Fallible[Tensor]
/// Executes `left [m, k] @ residentB^T [n, k]` on GPU and returns the last-row argmax column index.
export fn matmulResidentTArgmax(ctx: &MetalContext, left: &Tensor, bufB: &DeviceBuffer) -> Fallible[Int]
/// The refusal kind of a native status.
export fn errorKindFor(code: Int) -> Error.ErrorKind
/// Refuses a native status other than success, naming the operation `op`.
export fn checkCode(rc: Int32, op: Str) -> Fallible[()]
```

## Contract

- `MetalContext`: opaque generation-tagged context handle with its own Metal command queue, staging buffers, MPS cache, resident buffer table, and memory budget.
- `DeviceBuffer`: opaque generation-tagged device buffer handle owned by a `MetalContext`.
- `batchBegin` / `batchCommitWait`: records multiple GPU-to-GPU operations (`devMatmul`, `devBinary`, `devUnary`, `devSwiglu`, `devRmsNorm`, `devSoftmax`) into a single command buffer without intermediate host synchronization.
- Reads (`downloadTensor`, `gatherRow`, `matmulResidentTArgmax`) inside an open batch submit the recorded work first. The batch stays open until `batchCommitWait`.
- Releasing a buffer inside a batch does not submit. Recorded work keeps its buffers alive until the batch commits.
- Device operations compare shapes, not element counts, in full and half precision. An RMS norm weight is `[1, cols]`.
- An upload whose element count differs from its shape is refused with `ShapeMismatch`.
- `loadBf16File` refuses a negative byte offset.
- `matmulResidentTArgmax` needs a rank-2 left operand.
- `destroy` frees everything first, then reports a failed last submission.
- A product of one half-precision row (`devMatmul`, `matmulResidentTArgmax`) runs on the system's matrix-vector routine. Products of two or more rows, and all full-precision products, run on the matrix-matrix routine.
- Every half-precision product is within one unit roundoff (2^-11) of the exact sum, relative to the sum of the magnitudes of its terms.

## Grill Log

- **Q:** Why separate `Context.pudu` from `Bridge.pudu`?
  **A:** Resolved — Keeping stateless/default-context FFI in `Bridge.pudu` and stateful context/batching/residency in `Context.pudu` keeps both files under 500 lines and separates concerns cleanly.
- **Q:** Why does a read keep the batch open?
  **A:** A read needs the results of the recorded work, so the work is submitted at the read. The batch stays open so later operations can still join it, and the single commit at `batchCommitWait` remains the only wait for the caller. _Rejected:_ closing the batch on every read, which would split one command buffer into many. **RESOLVED**
- **Q:** Why does one half-precision row take another routine?
  **A:** Every decoding step multiplies one row by every weight. On an M1 the matrix-matrix routine reads one half-precision row at 0.8 to 16 GB/s, and the matrix-vector routine at 12 to 63 GB/s. For a `[4864, 896]` weight that is 11.9 ms against 0.6 ms. The largest error for one row grows from about 2.2e-4 to 1.3e-3, the same as products of several rows already have. _Rejected:_ the matrix-vector routine for several rows, which is 2 to 67 times slower there; and for full precision, where the matrix-matrix routine is as fast. **RESOLVED**

## Referenced by

- [[src/_MOC]]
- [[src/Kit/Metal/Backend/Bridge]]
- [[src/Kit/Compute/Memory/Residency]]
- [[src/Kit/Metal/Backend/Resident]]
- [[test/Kit/DeviceRowProductTest]]
