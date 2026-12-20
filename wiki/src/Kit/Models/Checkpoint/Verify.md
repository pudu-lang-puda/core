---
type: module
path: "@root/src/Kit/Models/Checkpoint/Verify.pudu"
fidelity: Active
subsystem: "[[Model infrastructure]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, models, checkpoint, verify, deep]
aliases: [Verify, Kit.Models.Checkpoint.Verify]
---

# Verify

> /** @Kit.Models.Checkpoint.Verify — deterministic checkpoint replay verification and parameter-level difference localization */

## Purpose

Provides deterministic checkpoint integrity verification and exact parameter-level difference localization (`diffStores`, `verifyExactTransition`), enabling a verifier to detect even a single-bit parameter discrepancy between an expected and claimed parameter store and pinpoint the exact parameter name, element index, and magnitude delta.

## Interface

### Signatures

```pudu
export type ParamDiff = { name: Str, firstDiffIndex: Int, diffCount: Int, maxAbsDelta: Float64, reason: Str }
export type StoreDiffReport = { exactMatch: Bool, checkedParams: Int, diffs: Array[ParamDiff] }

export fn diffStores(expected: &Store, claimed: &Store, tol: Float64) -> StoreDiffReport
export fn verifyExactMatch(expected: &Store, claimed: &Store) -> Bool
```

### Governance

- `verifyExactMatch` uses tolerance `0.0` (bit-exact equality across every element, shape, and key).
- Missing keys, extra unexpected keys, shape mismatches, and NaN values are all reported as distinct `ParamDiff` entries with `exactMatch = false`.

### Linkage

- **Requires:** `Std.Json`, `Std.Math.Float`, `Std.Order`, `Std.Show`, [[Store]], [[Tensor]]
- **Consumed by:** Qualification tests and checkpoint verification tools

## Algorithm

1. Walk every parameter in `expected.order`: verify presence in `claimed`, identical shape, and elementwise `|a[i] - b[i]| <= tol` (treating any `NaN` as a mismatch), recording the first divergent index, total differing element count, and maximum absolute delta.
2. Walk `claimed.order` to report any unexpected extra parameter not present in `expected`.

## Negative Logic (Prohibited Paths)

- Do NOT ignore extra parameters in `claimed` that were absent from `expected`.
- Do NOT treat `NaN == NaN` as matching.

## Edge Cases

- Two empty stores match with `exactMatch = true` and `checkedParams = 0`.
- A single-bit perturbation in one bias entry produces `exactMatch = false` with `diffCount = 1` and the exact `firstDiffIndex`.

## Depth

DEPTH status DEEP. Brings deterministic replay auditing and exact difference localization to `Kit.Models.Checkpoint`.

## Grill Log

- **Q:** Should `diffStores` stop at the first mismatched parameter or report every mismatch?
  **A:** Report every mismatched parameter (and the first divergent index + total count within each) so callers get a complete diagnostic diff mask in one pass. **Status:** RESOLVED

## Referenced by

[[Models]]
