---
type: module
path: "@root/src/Kit/Models/Registry/Manifest.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, registry, manifest, deep]
aliases: [Manifest, Kit.Models.Registry.Manifest]
---

# Manifest

> /** @Kit.Models.Registry.Manifest — pinned pretrained model manifests, dtype provenance, license metadata, and parameter-mapping audit */

## Purpose

Provides version-controlled, machine-readable manifests for pretrained qualification models together with an explicit parameter-mapping audit classifying every checkpoint tensor (`Loaded`, `Transformed`, `Ignored`, `Missing`, `Unsupported`, `Invalid`).

## Interface

### Signatures

```pudu
export type MappingStatus = Loaded | Transformed | Ignored | Missing | Unsupported | Invalid
export type ParamMappingEntry = { sourceName: Str, targetName: Str, status: MappingStatus, detail: Str }
export type MappingReport = { entries: Array[ParamMappingEntry], loadedCount: Int, transformedCount: Int, ignoredCount: Int, missingCount: Int, unsupportedCount: Int, invalidCount: Int }
export type ModelManifest = { id: Str, repository: Str, revision: Str, family: ArchFamily, architecture: Str, configFile: Str, weightFiles: Array[Str], tokenizerFiles: Array[Str], expectedParamCount: Int, expectedTensorCount: Int, checkpointDtype: Str, importedDtype: Str, runtimeComputeDtype: Str, accumulatorDtype: Str, outputDtype: Str, licenseId: Str, licenseRedistributable: Bool, licenseNotes: Str, sha256: Str, inputContract: Str, outputContract: Str, requiredOps: Array[Str] }

export fn statusLabel(status: MappingStatus) -> Str
export fn qualificationCatalog() -> Array[ModelManifest]
export fn findManifest(id: Str) -> Option[ModelManifest]
export fn auditMapping(expectedKeys: &Array[Str], actualKeys: &Array[Str], ignoredKeys: &Array[Str], transformedKeys: &Array[Str]) -> MappingReport
export fn mappingPassed(report: &MappingReport) -> Bool
```

### Governance

- Every `MappingStatus` dispatches through a `const` factory table (`STATUS_LABELS`).
- A model fails mapping audit whenever `missingCount > 0`, `unsupportedCount > 0`, or `invalidCount > 0`.
- License redistributability is explicitly tracked per manifest; models with `other` licenses default to `licenseRedistributable = false`.

### Linkage

- **Requires:** `Std.Json`, `Std.Option`, `Std.Order`, `Std.Show`, [[Spec]]
- **Consumed by:** Qualification tests and reporting tools

## Algorithm

1. `qualificationCatalog` returns the pinned manifests for the three baseline qualification architectures (decoder Transformer, encoder Transformer, convolutional vision classifier).
2. `auditMapping` walks expected keys (marking present keys `Loaded` or `Transformed` when in `transformedKeys`, and absent keys `Missing`) and then walks actual checkpoint keys not in expected keys (marking them `Ignored` if listed in `ignoredKeys`, else `Unsupported`).

## Negative Logic (Prohibited Paths)

- Do NOT silently treat missing required weights as passing.
- Do NOT claim `licenseRedistributable = true` when upstream license metadata is `other`.

## Edge Cases

- Empty `expectedKeys` and `actualKeys` yields a zero-count passing `MappingReport`.
- Keys present in both `expectedKeys` and `transformedKeys` are counted as `Transformed`, not `Loaded`.

## Depth

DEPTH status DEEP. Centralizes artifact provenance, dtype conversion disclosure, license status, and weight-mapping verification.

## Grill Log

- **Q:** Should `MappingStatus` dispatch via a `match` chain or a `const` factory table?
  **A:** A `const` factory table (`STATUS_LABELS: Map[MappingStatus, Str]`), honoring the repository kind-factory rule. **Status:** RESOLVED

- **Q:** Should `auditMapping` treat unmapped checkpoint keys as silently ignored?
  **A:** No. Only keys explicitly listed in `ignoredKeys` (such as batch-norm batch counters or unused auxiliary heads) are marked `Ignored`; all other unexpected keys are classified as `Unsupported`. **Status:** RESOLVED

## Referenced by

[[Models]]
