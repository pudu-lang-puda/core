---
type: module
path: "@root/src/Kit/Training/Ops/Qualification.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, ops, qualification, deep]
aliases: [Qualification, Kit.Training.Ops.Qualification]
---

# Qualification

> /** @Kit.Training.Ops.Qualification — numerical parity metrics, tolerance evaluation, memory accounting, and machine-readable qualification reports */

## Purpose

Computes rigorous numerical parity metrics (`maxAbsError`, `meanAbsError`, `rmse`, `maxRelError`, `cosineSimilarity`, `nanCount`, `infCount`) between native Pudu tensor outputs and reference outputs, evaluates them against documented per-architecture tolerances, and serializes structured JSON qualification reports.

## Interface

### Signatures

```pudu
export type QualificationStatus = Pass | PassWithLimitations | Fail | Blocked | NotQualified
export type ParityMetrics = { maxAbsError: Float64, meanAbsError: Float64, rmse: Float64, maxRelError: Float64, cosineSimilarity: Float64, nanCount: Int, infCount: Int, elementCount: Int }
export type ToleranceSpec = { maxAbsTol: Float64, meanAbsTol: Float64, minCosineSim: Float64, rationale: Str }
export type StageParity = { stageName: Str, metrics: ParityMetrics, passed: Bool }
export type MemoryAccounting = { logicalParamBytes: Int, physicalParamBytes: Int, storageOverheadRatio: Float64, checkpointDtype: Str, runtimeComputeDtype: Str }
export type CapabilityMatrix = { configParsing: Bool, safetensorsLoad: Bool, sha256Verified: Bool, weightMapping: Bool, forwardPass: Bool, numericalParity: Bool, inferenceTask: Bool, memoryProfiling: Bool, benchmarkMeasured: Bool, trainingSmoke: Bool }
export type QualificationReport = { modelId: Str, status: QualificationStatus, statusText: Str, stages: Array[StageParity], memory: MemoryAccounting, limitations: Array[Str], notes: Str }

export fn statusLabel(status: QualificationStatus) -> Str
export fn compareTensors(actual: &Tensor, reference: &Tensor) -> Fallible[ParityMetrics]
export fn compareArrays(actual: &Array[Float64], reference: &Array[Float64]) -> Fallible[ParityMetrics]
export fn withinTolerance(metrics: &ParityMetrics, tol: &ToleranceSpec) -> Bool
export fn reportToJson(report: &QualificationReport) -> Str
```

### Governance

- `QualificationStatus` maps to canonical report labels through a `const` factory table (`STATUS_LABELS`).
- Any non-zero `nanCount` or `infCount` automatically fails `withinTolerance`.
- `compareTensors` requires identical shapes and non-empty tensors, returning `ShapeMismatch` or `InvalidArgument` otherwise.
- `compareArrays` averages over the finite pairs only. A pair with a NaN or an infinite value on either side is excluded and counted in `nanCount` or `infCount`. Inputs with no finite pair are refused with `InvalidArgument`.

- The root-mean-square error and the cosine denominator read `Elementary.sqrt`, so an undefined element gives an undefined error or similarity.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Option`, `Std.Order`, `Std.Show`, [[Error]], [[Tensor]]
- **Consumed by:** Qualification test suites and report generators

## Algorithm

1. Walk elementwise over `actual` and `reference`, counting `NaN` and `Inf` entries, tracking `maxAbs`, `sumAbs`, `sumSq`, `maxRel` (using `max(|ref|, 1e-12)` denominator), and `dot`, `normA`, `normB` for cosine similarity.
2. `withinTolerance` checks `nanCount == 0 && infCount == 0 && maxAbsError <= tol.maxAbsTol && meanAbsError <= tol.meanAbsTol && cosineSimilarity >= tol.minCosineSim`.
3. `reportToJson` encodes `QualificationReport` via derived `Encode` and `Std.Json.encode`.

## Negative Logic (Prohibited Paths)

- Do NOT ignore `NaN` or `Inf` values in `withinTolerance`.
- Do NOT accept shape mismatches by truncating to the shorter array.

## Edge Cases

- Zero-norm identical zero vectors report `cosineSimilarity = 1.0`.
- Single-zero versus non-zero vector reports `cosineSimilarity = 0.0`.

## Depth

DEPTH status DEEP. Provides the complete numerical parity and structured qualification reporting surface for real-model validation.

## Grill Log

- **Q:** How should cosine similarity behave when both tensors are identically zero?
  **A:** Return `1.0` when both norms are zero and `maxAbsError == 0.0`, and `0.0` when only one norm is zero. **Status:** RESOLVED

- **Q:** Should relative error divide by zero when a reference value is `0.0`?
  **A:** No. Clamp the denominator floor to `1e-12` so exact zeros do not produce spurious infinities. **Status:** RESOLVED

## Referenced by

[[Training]]
