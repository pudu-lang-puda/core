---
type: changelog
tags: [changelog]
aliases: [Changelog, Ledger]
---

# Changelog

Dated ledger of logic deltas. Newest first. Each entry names the units it touches and the decision it follows, if any.

## 2026-12-16

- **Shared callback aliases.** Function types are named once in `Ai.Core.Functions.Callback` (`Callback`, `CallbackOf`, `Thunk`, `Transform`, `Combine`, `Mapper`, `Equality`, `Pairwise`, `Predicate`, `Projection`, `KeyOf`, `Opener`). Validation rules, elementwise kernels, reducers, and the random stream import the aliases; no signature spells an arrow type inline. The core tiers now start at Functions. See [[src/Ai/Core/Functions/Callback]] and the law in [[grammar/pudu]].
- **Matmul non-finite propagation and error surfacing.** The row path no longer skips zero factors, so a zero factor against infinity yields NaN on both kernel paths. A failed dot, axpy, filled block, or run slice returns an `AiError` (`ShapeMismatch`, `InvalidArgument`, or `OutOfBounds`) instead of a silent zero or empty run. Regression facts `rowsNan` and `dotsNan` are in TensorTest. See [[src/Ai/Tensor/Ops/Linalg]].
- **64-bit saturation bounds.** Int64 saturates at 9223372036854774784 and UInt64 at 18446744073709549568, the largest binary64 values not above each maximum, so saturation never leaves the range. Facts `int64` and `uint64` are in CoreTest. See [[src/Ai/Core/Numeric/Precision]].
- **Initial foundation.** Units `core`, `random`, `metrics`, `tensor`, `compute`, `compute-cpu`, and `entry` are active. Core supplies errors, dtypes, shapes, devices, precision, and validation rules. Random supplies seeded SplitMix64 streams. Metrics supplies memory accounting by category. Tensor supplies strided storage, views, construction, elementwise, reduction, linear algebra, and joins. Compute supplies the backend contract and the refusing runtime. The CPU backend serves the host over packed binary64 lanes. The entry exposes `version`, `runtime`, and `capabilities`. See [[decisions/ADR-0002-binary64-lane-storage]] and [[decisions/ADR-0005-refuse-before-guess]].
- **Dependency gate with folder tiers.** `tools/Dag.pudu` reads `units.toml` and the source imports, and reports DAG001 to DAG013. Folders inside a unit are dependency tiers, gated by DAG012 and DAG013. See [[decisions/ADR-0001-single-package-internal-units]] and [[decisions/ADR-0003-folder-tiers]].
- **Layered folder restructure.** Source is arranged in folders that are layers and tiers: `Ai.Core` with Constants, Errors, Validation, Types, Platform, Numeric; `Ai.Tensor` with Storage, Layout, Construct, Ops, Compose; `Ai.Compute` with Contracts and Dispatch; `Ai.Cpu` with Constants, Config, Backend.
- **Internal fluent validation.** Validators are built with schema and check over the external validator package, exported as validateX, and enforced to `AiError`. See [[decisions/ADR-0004-internal-fluent-validation]].
- **CPU options validator.** The CPU backend's worker count is bounded from 1 to 256 and refused with code AI0301 outside that range.

## Referenced by

- [[00-INDEX]]
- [[handoffs/2026-12-16-foundation|Foundation handoff]]
