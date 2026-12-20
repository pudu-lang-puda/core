---
type: module
path: "@root/src/Kit/Metal/Config/Options.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, config, validation]
aliases: [MetalOptions]
---

# Options

> `@Kit.Metal.Config.Options`: configuration and `HasValidator` schema for the Apple Silicon Metal backend.

## Purpose

Defines and validates Metal runtime parameters: working set budget (`maxWorkingSetMb`), elementwise kernel fusion toggle (`enableFusion`), and command buffer queue depth (`commandBufferDepth`).

## Interface

### Signatures

```pudu
export type MetalOptions = { maxWorkingSetMb: Int, enableFusion: Bool, commandBufferDepth: Int } derives Show, Ord, Encode, Decode
export const DEFAULT: MetalOptions
export fn validateOptions(options: &MetalOptions) -> Validation.ValidationResult
export fn checked(options: MetalOptions) -> Result[MetalOptions, KitError]
```

### Linkage

- **Requires:** `Std.Json`, `Std.Order`, `Std.Show`, `Kit.Core.Errors.Error`, `Kit.Core.Validation.Predicates`, `Kit.Core.Validation.Provider`, `Kit.Core.Validation.Rules`, `PuduLangValidator`.
- **Consumed by:** `Kit.Metal.Backend.Metal`, `test/Kit/ComputeTest`.

## Algorithm

Validates `maxWorkingSetMb` in `[64, 196608]` and `commandBufferDepth` in `[1, 64]` via `HasValidator` and `Provider.enforce`.

## Negative Logic (Prohibited Paths)

- Refuse zero or negative memory budgets or command depths.

## Depth

DEPTH DEEP. Single validated boundary for Metal configuration.

## Grill Log

- **Q:** What default working set budget is safe on an 8GB unified-memory Apple Silicon machine?
  **A:** 4096 MB (half of 8GB unified RAM, leaving headroom for macOS). _Rationale:_ respects the 8GB unified-memory constraint. _Rejected:_ 8192 MB (causes swap/OOM). **RESOLVED**

## Referenced by

[[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]
