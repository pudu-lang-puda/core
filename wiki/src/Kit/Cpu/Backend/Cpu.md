---
type: module
path: "@root/src/Kit/Cpu/Backend/Cpu.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit/Cpu/Backend/Cpu|Cpu backend]]"
depth_score: 0.64
depth_status: DEEP
coupling: 3.0
interface_stability: 0.9
tags: [module, deep, cpu, backend]
aliases: [Cpu, Kit.Cpu.Backend.Cpu]
---

# Cpu backend

> /** @Kit.Cpu.Backend.Cpu: the native CPU backend, packed binary64 lane kernels on the host processor */

## Purpose

The host implementation of the [[src/Kit/Compute/Contracts/Backend|Backend contract]]. It runs the tensor unit's kernels; the lane passes inside those kernels are vectorized by the language's native lane runtime. Storage already lives in host memory, so `upload` and `download` return the tensor unchanged. Complex dtypes are declared by the foundation but not executed here; the capability report omits them, and dispatch refuses them.

## Interface

### Signatures

```pudu
type Cpu = { workers: Int }

fn create(options: Options) -> Result[Cpu, KitError]

fn host() -> Cpu

impl Backend for Cpu {
  fn capability(self: &Self) -> Capability
  fn binary(self: &Self, op: Binary, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
  fn unary(self: &Self, op: Unary, tensor: &Tensor) -> Result[Tensor, KitError]
  fn compare(self: &Self, op: Compare, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
  fn reduce(self: &Self, op: Reduction, tensor: &Tensor, axis: Int, keep: Bool) -> Result[Tensor, KitError]
  fn matmul(self: &Self, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
  fn softmax(self: &Self, tensor: &Tensor, axis: Int) -> Result[Tensor, KitError]
  fn upload(self: &Self, tensor: &Tensor) -> Result[Tensor, KitError]
  fn download(self: &Self, tensor: &Tensor) -> Result[Tensor, KitError]
}
```

The reported capability is fixed: name `cpu`, device `Devices.CPU`, available `true`, vector width `Limits.LANE_WIDTH`, all six operation families, and these thirteen real dtypes: Bool, the four signed integers, the four unsigned integers, Float16, BFloat16, Float32 and Float64.

### Governance

- Construction goes through `create` or `host`. Both produce a `Cpu` whose `workers` has passed the options rules.
- The reported dtype list contains no complex dtype until its kernels exist.
- Kernels are delegated to the tensor unit. This unit adds no arithmetic of its own.

### Linkage

- **Requires:** [[src/Kit/Compute/Contracts/Backend|Backend contract]] (`Backend`, `Capability`, `Operation` families), [[src/Kit/Cpu/Config/Options|Options]] (`checked`, `SINGLE`), [[src/Kit/Cpu/Constants/Limits|Limits]] (`LANE_WIDTH`), [[src/Kit/Core/Platform/Device|Device]] (`CPU`), [[src/Kit/Core/Types/DType|DType]], [[src/Kit/Core/Errors/Error|KitError]], [[src/Kit/Tensor/Ops/Elementwise|Elementwise operations]], [[src/Kit/Tensor/Ops/Linalg|Linear algebra]], [[src/Kit/Tensor/Ops/Reduce|Reduction operations]], [[src/Kit/Tensor/Storage/Tensor|Tensor]].
- **Consumed by:** [[src/Kit|Ai entry]] (registers `host()` in the default runtime), [[test/Kit/TensorTest|TensorTest]].

## Algorithm

1. `create(options)` passes `options` through `Configs.checked`. A failure returns its error unchanged.
2. On success `create` returns `Cpu` with the accepted `workers`.
3. `host()` returns `Cpu` with the single-worker default from `Configs.SINGLE`.
4. `capability()` returns the fixed capability record described above.
5. `binary`, `unary`, `compare`, `reduce`, `matmul` and `softmax` forward to the tensor unit's elementwise, reduction and linear algebra operations with the same arguments.
6. `upload` and `download` return `Ok` of a copy of the tensor value.

## Negative Logic (Prohibited Paths)

- Do NOT report a complex dtype in `capability`. Dispatch depends on that report.
- Do NOT construct a `Cpu` record outside `create` or `host`. Its fields are exported; callers must not bypass the bounds check.
- Do NOT add arithmetic in this unit. Kernels belong to the tensor unit.
- Do NOT let a kernel failure be replaced by a default tensor. Forward the `Err`.
- Do NOT import another backend.

## Edge Cases

- A complex-dtype operation reaches dispatch, which refuses it with `UnsupportedOperation`; this unit never sees it.
- `create` with `workers` outside the bounds returns the invalid-argument error from the options unit.
- `workers` is carried in the record. The kernel delegations in this unit do not pass it, so fan-out is not yet bounded by this unit. Recorded as an open item in the Grill Log.

## Depth

DEPTH 0.64 (DEEP). A small record and two constructors front a full backend contract with eight methods; the kernels stay in the tensor unit.
Deletion test: removing it leaves no implementation of the contract for the host, so the default runtime could not run any operation.

## Grill Log

- **Q:** Should `upload` and `download` copy the data? **[RESOLVED]**
  **A:** No. The tensor already lives in host memory, so the value is returned as an `Ok` of the same tensor value. _Rationale:_ a transfer to the same device has no cost to hide. _Rejected:_ a deep copy (time spent for no effect).
- **Q:** Should complex dtypes be reported as unsupported or omitted? **[RESOLVED]**
  **A:** Omitted from the capability, so dispatch refuses them through the normal rule. _Rationale:_ one refusal path for every unimplemented dtype. _Rejected:_ reporting them and failing inside the kernel (a late error at the wrong layer).
- **Q:** Should construction accept any worker count? **[RESOLVED]**
  **A:** No. `create` runs the options rules and returns `Err` on failure. _Rejected:_ accepting any count and clamping (hides misconfiguration).
- **Q:** Should `host()` return a result? **[RESOLVED]**
  **A:** No. One worker is always valid, so the default cannot fail. _Rejected:_ a result type for an infallible constant.
- **Q (open item):** `workers` is stored but not passed to the kernel delegations. **[RESOLVED AS OPEN]**
  **A:** Recorded, not changed here. The bound is enforced at construction; enforcing fan-out is a kernel change owned by the tensor unit. _Rejected:_ silently passing `workers` through this unit without a kernel parameter to receive it.

## Variants

Rejected shapes:

- Heap-allocated backend object with mutable state: the record is immutable and nothing needs mutation.
- Per-call worker selection: the bound is fixed at construction, so each call reads the same value.

## Referenced by

[[src/Kit/Cpu/_MOC|Cpu]] · [[src/Kit|Ai entry]] · [[test/Kit/TensorTest|TensorTest]] · [[src/Kit/Compute/Dispatch/Runtime|Runtime]]
