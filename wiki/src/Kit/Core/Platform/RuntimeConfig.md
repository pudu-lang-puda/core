---
type: module
path: "@root/src/Kit/Core/Platform/RuntimeConfig.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, platform, core, runtime-config]
aliases: [RuntimeConfig, runtime-config]
---

# RuntimeConfig

> `@Kit.Core.Platform.RuntimeConfig`: immutable runtime configuration, precision and autocast policy, determinism flags, thread-pool settings, and accelerator discovery.

## Purpose

Centralizes process-wide execution policy as an immutable `RuntimeSettings` value transformed by pure functions. Callers pass and evolve `RuntimeSettings` explicitly rather than mutating hidden global state, enabling deterministic testing, isolated execution scopes, and validated configuration updates.

## Interface

### Signatures

```pudu
export type PrintOptions = {
  precision: Int,
  threshold: Int,
  edgeitems: Int,
  linewidth: Int,
  sciMode: Option[Bool]
}

export type MatmulPrecision = Highest | High | Medium
export type MatmulPrecisionInfo = { name: Str, rank: Int }

export type DeterministicMode = Off | Warn | Error
export type DeterministicModeInfo = { name: Str, enabled: Bool, warnOnly: Bool }

export type RuntimeSettings = {
  defaultDtype: DType,
  defaultDevice: Device,
  numThreads: Int,
  numInteropThreads: Int,
  threadsInitialized: Bool,
  matmulPrecision: MatmulPrecision,
  deterministicMode: DeterministicMode,
  anomalyEnabled: Bool,
  anomalyCheckNan: Bool,
  warnAlways: Bool,
  flushDenormal: Bool,
  printOptions: PrintOptions,
  autocastEnabled: Bool,
  autocastCpuEnabled: Bool,
  autocastDtype: DType,
  autocastCpuDtype: DType,
  autocastGpuDtype: DType,
  autocastCacheEnabled: Bool,
  autocastCacheGeneration: Int,
  autocastNesting: Int,
  distributedEnabled: Bool
}

export fn defaultSettings() -> RuntimeSettings
export fn matmulPrecisionInfo(mode: MatmulPrecision) -> MatmulPrecisionInfo
export fn deterministicModeInfo(mode: DeterministicMode) -> DeterministicModeInfo

export fn getDefaultDtype(settings: &RuntimeSettings) -> DType
export fn setDefaultDtype(settings: &RuntimeSettings, dtype: DType) -> Fallible[RuntimeSettings]
export fn getDefaultDevice(settings: &RuntimeSettings) -> Device
export fn setDefaultDevice(settings: &RuntimeSettings, device: Device) -> Fallible[RuntimeSettings]
export fn setDefaultTensorType(settings: &RuntimeSettings, dtype: DType, device: Device) -> Fallible[RuntimeSettings]

export fn getNumThreads(settings: &RuntimeSettings) -> Int
export fn setNumThreads(settings: &RuntimeSettings, threads: Int) -> Fallible[RuntimeSettings]
export fn getNumInteropThreads(settings: &RuntimeSettings) -> Int
export fn setNumInteropThreads(settings: &RuntimeSettings, threads: Int) -> Fallible[RuntimeSettings]
export fn initNumThreads(settings: &RuntimeSettings) -> RuntimeSettings

export fn getFloat32MatmulPrecision(settings: &RuntimeSettings) -> MatmulPrecision
export fn setFloat32MatmulPrecision(settings: &RuntimeSettings, precision: MatmulPrecision) -> RuntimeSettings

export fn useDeterministicAlgorithms(settings: &RuntimeSettings, enabled: Bool, warnOnly: Bool) -> RuntimeSettings
export fn areDeterministicAlgorithmsEnabled(settings: &RuntimeSettings) -> Bool
export fn isDeterministicAlgorithmsWarnOnlyEnabled(settings: &RuntimeSettings) -> Bool
export fn getDeterministicDebugMode(settings: &RuntimeSettings) -> DeterministicMode
export fn setDeterministicDebugMode(settings: &RuntimeSettings, mode: DeterministicMode) -> RuntimeSettings

export fn setAnomalyEnabled(settings: &RuntimeSettings, enabled: Bool, checkNan: Bool) -> RuntimeSettings
export fn isAnomalyEnabled(settings: &RuntimeSettings) -> Bool
export fn isAnomalyCheckNanEnabled(settings: &RuntimeSettings) -> Bool
export fn setWarnAlways(settings: &RuntimeSettings, enabled: Bool) -> RuntimeSettings
export fn isWarnAlwaysEnabled(settings: &RuntimeSettings) -> Bool
export fn setFlushDenormal(settings: &RuntimeSettings, enabled: Bool) -> RuntimeSettings
export fn setPrintoptions(settings: &RuntimeSettings, options: PrintOptions) -> Fallible[RuntimeSettings]

export fn isAutocastEnabled(settings: &RuntimeSettings) -> Bool
export fn setAutocastEnabled(settings: &RuntimeSettings, enabled: Bool) -> RuntimeSettings
export fn isAutocastCpuEnabled(settings: &RuntimeSettings) -> Bool
export fn setAutocastCpuEnabled(settings: &RuntimeSettings, enabled: Bool) -> RuntimeSettings
export fn getAutocastDtype(settings: &RuntimeSettings) -> DType
export fn setAutocastDtype(settings: &RuntimeSettings, dtype: DType) -> Fallible[RuntimeSettings]
export fn getAutocastCpuDtype(settings: &RuntimeSettings) -> DType
export fn setAutocastCpuDtype(settings: &RuntimeSettings, dtype: DType) -> Fallible[RuntimeSettings]
export fn getAutocastGpuDtype(settings: &RuntimeSettings) -> DType
export fn setAutocastGpuDtype(settings: &RuntimeSettings, dtype: DType) -> Fallible[RuntimeSettings]
export fn isAutocastCacheEnabled(settings: &RuntimeSettings) -> Bool
export fn setAutocastCacheEnabled(settings: &RuntimeSettings, enabled: Bool) -> RuntimeSettings
export fn clearAutocastCache(settings: &RuntimeSettings) -> RuntimeSettings
export fn autocastIncrementNesting(settings: &RuntimeSettings) -> RuntimeSettings
export fn autocastDecrementNesting(settings: &RuntimeSettings) -> Fallible[RuntimeSettings]

export fn currentAccelerator(settings: &RuntimeSettings) -> Option[Device]
export fn isAvailable(settings: &RuntimeSettings, kind: DeviceKind) -> Bool
export fn getDeviceModule(kind: DeviceKind) -> Str
export fn isDistributed(settings: &RuntimeSettings) -> Bool
export fn synchronize(device: &Device) -> Fallible[()]
export fn wait(device: &Device) -> Fallible[()]
export fn assertCondition(condition: Bool, message: Str) -> Fallible[()]
```

### Governance

- `MatmulPrecision` and `DeterministicMode` are closed enums whose facts are stored in module-level `const` factory tables (`MATMUL_PRECISIONS` and `DETERMINISTIC_MODES`).
- Every fallible setter validates its arguments and refuses invalid inputs with a categorized `KitError` rather than clamping or substituting defaults.
- All state transitions are pure functional transforms returning a new `RuntimeSettings` record via record spread.
- Resides in tier `Platform` of `Kit.Core`, importing only `Errors`, `Types`, and `Platform`.
- [[Tape]] `configured` reads `autocastEnabled`, `autocastCpuEnabled`, `autocastDtype`, `autocastCpuDtype`, `anomalyEnabled`, and `anomalyCheckNan`. It sets the lowered region and the NaN watch of a new tape from them. This module opens no region itself.

### Linkage

- **Requires:** [[Error]], [[DType]], [[Device]].
- **Consumed by:** runtime dispatch, autocast scopes, and diagnostics across higher layers.

## Algorithm

1. `defaultSettings()` returns a baseline `RuntimeSettings` value targeting `Float32`, `Device.CPU`, single-threaded pools, `Highest` matmul precision, `Off` determinism, and disabled autocast with `Float16` (general/GPU) and `BFloat16` (CPU) dtypes.
2. Floating-point setters (`setDefaultDtype`, `setAutocastDtype`, `setAutocastCpuDtype`, `setAutocastGpuDtype`) check `DType.isFloating(dtype)` and reject non-floating dtypes with `UnsupportedDType`.
3. Device setters and barriers (`setDefaultDevice`, `synchronize`, `wait`) reject negative ordinals (`InvalidArgument` for configuration, `DeviceUnavailable` for barriers).
4. Thread-pool setters (`setNumThreads`, `setNumInteropThreads`) reject counts below `1` with `InvalidArgument`.
5. `setPrintoptions` rejects negative `precision`, `threshold`, or `edgeitems`, and rejects `linewidth < 1`.
6. Determinism queries (`areDeterministicAlgorithmsEnabled`, `isDeterministicAlgorithmsWarnOnlyEnabled`) read precomputed boolean flags from `DETERMINISTIC_MODES`.
7. `clearAutocastCache` advances `autocastCacheGeneration` by `1` to invalidate cached autocast entries purely; `autocastDecrementNesting` rejects underflow below `0`.
8. `currentAccelerator` yields `Some(settings.defaultDevice)` when the default device is not `Cpu`, else `None`. `getDeviceModule` returns the canonical device family name from `Device.info`.

## Negative Logic (Prohibited Paths)

- Do NOT store mutable global runtime state; every setter returns an updated `RuntimeSettings`.
- Do NOT silently clamp invalid thread counts, print options, or negative autocast nesting depths; return `Err(KitError)`.
- Do NOT allow integer, logical, or complex dtypes as the default tensor dtype or autocast dtype.
- Do NOT dispatch `MatmulPrecision` or `DeterministicMode` properties via per-call match ladders; read the `const` factory tables.

## Edge Cases

- Calling `autocastDecrementNesting` when `autocastNesting == 0` returns `InvalidArgument`.
- Calling `setDefaultTensorType` with a valid dtype and an invalid device ordinal fails without partial mutation because transforms are pure.
- Calling `useDeterministicAlgorithms(settings, false, true)` sets `DeterministicMode.Off` so `warnOnly` never activates determinism on its own.
- `isAvailable(settings, Device.Cpu)` is always `true`.

## Depth

DEPTH DEEP. Encapsulates all runtime execution policy, autocast nesting and cache epochs, determinism semantics, and accelerator discovery behind one immutable value and validated transforms.

## Grill Log

- **Q:** Should `RuntimeSettings` be mutated in place or transformed purely?
  **A:** Transformed purely via record spread. _Rationale:_ pure value transforms eliminate global state hazards, keep tests isolated, and align with Pudu's immutable-by-default data model. _Rejected:_ mutable module-level globals. **RESOLVED**
- **Q:** Should `setDefaultDtype` and autocast dtype setters accept non-floating dtypes?
  **A:** No, they must refuse non-floating dtypes with `UnsupportedDType`. _Rationale:_ default tensor creation and mixed-precision autocasting operate on real floating-point formats; refusing invalid inputs at the boundary prevents silent downstream errors. _Rejected:_ accepting arbitrary dtypes or silently falling back to `Float32`. **RESOLVED**
- **Q:** How should `clearAutocastCache` work on an immutable `RuntimeSettings`?
  **A:** Increment an integer `autocastCacheGeneration` counter. _Rationale:_ downstream caches keyed by generation invalidate cleanly without requiring mutable side effects inside `Kit.Core`. _Rejected:_ returning `settings` unchanged as a no-op. **RESOLVED**
- **Q:** Should `DeterministicMode` queries match on the enum directly?
  **A:** No, dispatch through the `DETERMINISTIC_MODES` `const` factory table. _Rationale:_ satisfies the closed-kind factory-table law and keeps all mode semantics in one declarative table. _Rejected:_ per-call match expressions. **RESOLVED**

## Variants

- Rejected: splitting print options, autocast, and thread settings into separate top-level config records without a unifying `RuntimeSettings` aggregate, which would force callers to thread multiple independent state values through every execution boundary.

## Referenced by

[[Tape]]
