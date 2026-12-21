---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/MuonCompat.pudu
---

# `Kit.Optim.Engine.MuonCompat`

Concise optimizer compatibility surface for `Kit.Optim.Engine.Muon`, multi-tensor Stochastic Weight Averaging (`getSwaMultiAvgFn`), and functional gradient zeroing (`zeroGrad`).

## Exports

- `MultiAvgInput`, `MultiAvgFn`
- `muon`, `getSwaMultiAvgFn`, `zeroGrad`

## Grill Log

- **Q**: Why does `muon` delegate directly to `Kit.Optim.Engine.Muon.apply`?
  **A**: Keeps the Newton-Schulz orthogonalization and momentum-buffer logic in a single module while exposing the concise entry-point name alongside `Kit.Optim.Engine.Compat`.
- **Q**: How does `getSwaMultiAvgFn` avoid inline function types?
  **A**: It returns `MultiAvgFn`, an alias of `Kit.Core.Functions.Callback.TryMapper[MultiAvgInput, Array[Tensor], KitError]`, and delegates each tensor pair to `AdvancedOpt.swaUpdate`.
- **Q**: Why does `zeroGrad` allocate fresh zero tensors via `Create.zeros`?
  **A**: Preserves value semantics and matches both the shape and `DType` of every input gradient tensor without mutating caller buffers.

## Referenced by

- [[src/Kit/Optim/README]]
