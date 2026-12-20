---
type: module
path: "@root/src/Kit/Compute/Contracts/Backend.pudu"
fidelity: Active
subsystem: "[[Execution abstractions]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit/Compute/Contracts/Backend|Backend]]"
depth_score: 0.72
depth_status: DEEP
coupling: 1.0
interface_stability: 0.9
tags: [module, deep, compute, contract]
aliases: [Backend, Kit.Compute.Contracts.Backend]
---

# Backend

> /** @Kit.Compute.Contracts.Backend: the contract every hardware backend implements, and what it reports it can do */

## Purpose

The contract every hardware backend implements. It names operations by kind, moves tensors in and out of a backend, and reports a [[src/Kit/Compute/Contracts/Backend#Capability|Capability]] describing device, dtypes, operation families and vector width. The contract never names a concrete backend. Backend units depend on this unit; this unit depends on no backend. Backends never depend on each other: they collaborate only through the [[src/Kit/Compute/Dispatch/Runtime|Runtime]], which holds them as `dynamic Backend`.

## Interface

### Signatures

```pudu
type Operation = Elementwise | Comparison | Reductions | MatrixProduct | Normalization | Transfer

type Capability = { name: Str, device: Device, available: Bool, dtypes: Array[DType], operations: Array[Operation], vector: Int }

trait Backend {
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

fn supports(capability: &Capability, operation: Operation, dtype: DType) -> Bool
```

`Capability` fields: `name` is the backend name (for example `cpu`); `device` is the device it executes on; `available` records whether the device answered when the backend was created; `dtypes` lists the element types its kernels accept; `operations` lists the operation families it implements; `vector` is the native lane width in binary64 elements, one when scalar.

### Governance

- Every operation returns `Result[Tensor, KitError]`. Failure is an `Err`, never a panic or a sentinel tensor.
- `Operation` is a closed union. Adding a family is a contract change and requires a walk of `## Referenced by` in the same task.
- `supports` is the only acceptance predicate. Dispatch decides by calling it and makes no other availability check.
- `capability` is the only way a backend describes itself to the runtime.

### Linkage

- **Requires:** [[src/Kit/Core/Platform/Device|Device]], [[src/Kit/Core/Types/DType|DType]], [[src/Kit/Core/Errors/Error|KitError]], [[src/Kit/Tensor/Ops/Elementwise|Elementwise operations]], [[src/Kit/Tensor/Ops/Reduce|Reduction operations]], [[src/Kit/Tensor/Storage/Tensor|Tensor]].
- **Consumed by:** [[src/Kit/Compute/Dispatch/Runtime|Runtime]], [[src/Kit/Cpu/Backend/Cpu|Cpu backend]].

## Algorithm

1. A backend answers `capability` with its name, device, availability, accepted dtypes, operation families and lane width.
2. `supports(capability, operation, dtype)` is true exactly when all three hold: `available` is true, `operations` contains `operation`, and `dtypes` contains `dtype`.
3. Operation families are matched by the `Operation` value. No string names are compared.
4. `upload` and `download` move a tensor onto and off a backend. Both return a result, so a device failure is reported rather than hidden.
5. Each compute method receives borrowed tensors and returns a new tensor. Inputs are never mutated.

## Negative Logic (Prohibited Paths)

- Do NOT name a concrete backend in this unit or import one.
- Do NOT report a dtype or operation family in `capability` that the backend does not execute.
- Do NOT return a value on failure. Use `Err` with an `KitError`.
- Do NOT bypass `supports` in dispatch by checking `dtypes` or `operations` directly.
- Do NOT make `upload` or `download` infallible.

## Edge Cases

- An unavailable backend fails `supports` for every operation, even when it lists them.
- An empty `operations` list accepts nothing.
- A `vector` of one reports a scalar backend; dispatch does not treat lane width as a selection criterion.

## Depth

DEPTH 0.72 (DEEP). Eight methods and one predicate hide device-specific kernels behind a single seam.
Deletion test: removing the trait scatters per-device conditionals across the runtime and every caller.

## Grill Log

- **Q:** Should the set of backends be a closed enum in this unit? **[RESOLVED]**
  **A:** No. The contract is a trait every device implements, so new devices need no edit here. _Rationale:_ the contract must not name the backends that depend on it. _Rejected:_ a closed enum of known backends (forces edits in the contract for every device).
- **Q:** Should `supports` consult `available`? **[RESOLVED]**
  **A:** Yes. An unavailable device must never be selected. _Rationale:_ availability is part of what a backend reports, so the single predicate covers it. _Rejected:_ a separate availability check in dispatch (duplicates the rule and can drift).
- **Q:** Should operation families be a closed union or strings? **[RESOLVED]**
  **A:** A closed union. Dispatch matches on it exhaustively. _Rejected:_ string names (typo-prone, no exhaustiveness check).
- **Q:** Should `upload` and `download` return a result? **[RESOLVED]**
  **A:** Yes. _Rationale:_ transfers can fail on a real device and the caller must see it. _Rejected:_ infallible transfer (hides device failures).

## Variants

Rejected interface shapes:

- Enum of known backends: forces the contract to change for each device.
- Capability as one method per operation: multiplies the surface and gives no single acceptance predicate.
- String operation names: no exhaustive matching and no compile-time check of coverage.

## Referenced by

[[src/Kit/Compute/_MOC|Compute]] · [[src/Kit/Compute/Dispatch/Runtime|Runtime]] · [[src/Kit/Cpu/Backend/Cpu|Cpu backend]] · [[src/Kit/Cpu/_MOC|Cpu]] · [[src/Kit|Ai entry]]
