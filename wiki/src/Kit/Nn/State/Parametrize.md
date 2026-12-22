---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Parametrize.pudu
---

# `Kit.Nn.State.Parametrize`

Parameter and buffer wrappers, lazy initialization descriptors, spectral and weight normalization materialization, composable parametrization lists, pruning container helpers, and zero-draw initialization bypass.

## Exports

- `Parameter`, `Buffer`, `UninitializedParameter`, `UninitializedBuffer`, `isLazy`
- `spectralNorm`, `removeSpectralNorm`, `removeWeightNorm`
- `ParametrizationList`, `registerParametrization`, `removeParametrizations`, `isParametrized`, `transferParametrizationsAndParams`
- `PruningContainer`, `isPruned`, `removePruning`
- `skipInit`

### Governance

- The weight norm reads `Elementary.sqrt`, so an undefined weight gives an undefined normalized weight.

## Grill Log

- **Q**: Why place `Parametrize` in the `State` tier instead of `Modules`?
  **A**: All parametrization, pruning, and parameter-wrapper operations act directly on `Tensor` and `Kit.Nn.State.Store` without needing `Module` forward passes, keeping the `State` tier self-contained and reusable by higher tiers. **RESOLVED**
- **Q**: How does `ParametrizationList` avoid inline function types in records and signatures?
  **A**: It stores transforms using `Attempt[Tensor]`, complying with the grammar rule against inline `fn(...)` types. **RESOLVED**
- **Q**: How does `Store` track parametrized and pruned entries without mutating `Store`'s record schema?
  **A**: Parametrized entries store their frozen base tensor under `"parametrizations." + name + ".original"`, and pruned entries pair `name + "_orig"` with `name + "_mask"`, allowing `isParametrized`, `removeParametrizations`, `isPruned`, and `removePruning` to operate purely on `Store`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
