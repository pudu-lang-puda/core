---
type: module
path: "@root/src/Kit/Compute/Dispatch/Runtime.pudu"
fidelity: Active
subsystem: "[[Execution abstractions]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit/Compute/Dispatch/Runtime|Runtime]]"
depth_score: 0.66
depth_status: DEEP
coupling: 2.0
interface_stability: 0.88
tags: [module, deep, compute, dispatch]
aliases: [Runtime, Kit.Compute.Dispatch.Runtime]
---

# Runtime

> /** @Kit.Compute.Dispatch.Runtime: the registry of backends and the dispatch that picks one per operation */

## Purpose

Holds the registered [[src/Kit/Compute/Contracts/Backend|backends]] as `dynamic Backend` values in preference order, together with a `Fallback` policy, and picks one backend per operation. Backends are registered by whoever builds the runtime, so this unit never imports a concrete backend. The default policy refuses an operation that no backend declares; it never guesses.

## Interface

### Signatures

```pudu
type Fallback = Refuse | AnyCapable

type Runtime = { backends: Array[dynamic Backend], fallback: Fallback }

fn empty(fallback: Fallback) -> Runtime
fn register(runtime: &Runtime, backend: dynamic Backend) -> Runtime
fn capabilities(runtime: &Runtime) -> Array[Capability]
fn select(runtime: &Runtime, operation: Operation, tensor: &Tensor) -> Result[dynamic Backend, KitError]
fn binary(runtime: &Runtime, op: Binary, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
fn unary(runtime: &Runtime, op: Unary, tensor: &Tensor) -> Result[Tensor, KitError]
fn compare(runtime: &Runtime, op: Compare, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
fn reduce(runtime: &Runtime, op: Reduction, tensor: &Tensor, axis: Int, keep: Bool) -> Result[Tensor, KitError]
fn matmul(runtime: &Runtime, left: &Tensor, right: &Tensor) -> Result[Tensor, KitError]
fn softmax(runtime: &Runtime, tensor: &Tensor, axis: Int) -> Result[Tensor, KitError]
```

### Governance

- `Fallback` has two variants only: `Refuse` and `AnyCapable`. The default built by the entry unit is `Refuse`.
- A refusal is an `UnsupportedOperation` or `UnsupportedDType` error. Its message names the operation, the dtype and the place.
- Registration order is preference order. The first capable backend wins.
- Operation entry points select a backend with the `Operation` family value that matches the operation, never with an ad hoc name.

### Linkage

- **Requires:** [[src/Kit/Compute/Contracts/Backend|Backend contract]] (`Backend`, `Capability`, `Operation`, `supports`), [[src/Kit/Core/Platform/Device|Device]] (`render`, `CPU`), [[src/Kit/Core/Types/DType|DType]] (`name`), [[src/Kit/Core/Errors/Error|Error]] (`fail`, `UnsupportedOperation`), [[src/Kit/Tensor/Ops/Elementwise|Elementwise operations]], [[src/Kit/Tensor/Ops/Reduce|Reduction operations]], [[src/Kit/Tensor/Storage/Tensor|Tensor]].
- **Consumed by:** [[src/Kit|Ai entry]] (builds the default runtime), [[src/Kit/Compute/_MOC|Compute]].

## Algorithm

1. `select` walks `backends` in order. For each backend it reads `capability()`.
2. A backend is chosen when its `device` equals the tensor's device and `supports(capability, operation, tensor.dtype)` holds.
3. When no backend matches, `select` applies the policy. `Refuse` returns `UnsupportedOperation` with the message built by `refusal`, naming the operation, the dtype and the rendered device.
4. `AnyCapable` scans again without the device condition and returns the first backend that accepts the operation and dtype. If none accepts, it returns the same refusal with the place `any device`.
5. Each operation entry point calls `select` with the matching family, then calls the chosen backend method. A failure from `select` propagates through `?`.

## Negative Logic (Prohibited Paths)

- Do NOT import a concrete backend unit.
- Do NOT fall back to a backend that the policy did not allow.
- Do NOT return an empty or default tensor when no backend runs an operation. Return the refusal.
- Do NOT change the refusal message shape. It names operation, dtype and place.
- Do NOT copy tensors between devices inside dispatch. Transfer is an explicit backend operation.

## Edge Cases

- No registered backends: `select` refuses under either policy.
- A tensor on a device no backend serves: `Refuse` refuses; `AnyCapable` may return a backend on another device, and the tensor is passed to it unchanged. Callers that use `AnyCapable` must upload first. See the Grill Log.
- A backend whose `capability()` is unavailable is skipped by `supports`.
- Complex dtypes not implemented by any registered backend are refused with `UnsupportedOperation` naming the dtype.

## Depth

DEPTH 0.66 (DEEP). Ten entry points share one selection path, so the policy, the refusal message and the preference rule live in exactly one place.
Deletion test: removing the unit forces every operation to repeat device and dtype matching and the refusal text.

## Grill Log

- **Q:** Which fallback policy is the default? **[RESOLVED]**
  **A:** `Refuse`. An operation no backend declares is an error. _Rationale:_ a silent substitute can produce a wrong result or a slow path the caller never chose. _Rejected:_ `AnyCapable` as default (guesses a backend).
- **Q:** What does a refusal carry? **[RESOLVED]**
  **A:** The error kind, the operation, the dtype and the place. _Rationale:_ the caller can act on a named refusal and tests can match it. _Rejected:_ returning no value (loses the diagnostic).
- **Q:** Does `AnyCapable` move the tensor to the chosen backend's device? **[RESOLVED]**
  **A:** No. Dispatch never copies tensors; `AnyCapable` selects by operation and dtype only. _Rationale:_ transfer is an explicit backend operation and an implicit copy would hide its cost. _Rejected:_ implicit upload inside dispatch (hidden cost, contradicts the transfer family). Callers that choose `AnyCapable` own the upload step.
- **Q:** How are backends held? **[RESOLVED]**
  **A:** As `dynamic Backend`. _Rationale:_ this unit depends only on the contract and never on a concrete backend. _Rejected:_ a generic parameter on `Runtime` (spreads type parameters through every caller).

## Variants

Rejected dispatch shapes:

- Priority numbers per backend: the registration order already expresses preference and needs no second ordering.
- A default-backend global: hides which backend ran an operation.

## Referenced by

[[src/Kit/Compute/_MOC|Compute]] · [[src/Kit|Ai entry]] · [[src/Kit/Compute/Contracts/Backend|Backend contract]] · [[test/Kit/TensorTest|TensorTest]]
