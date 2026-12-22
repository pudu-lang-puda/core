---
type: module
path: "@root/src/Kit/Optim/Engine/Muon.pudu"
fidelity: Active
subsystem: "[[Optim]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, optim, muon, newton-schulz, orthogonalization]
---

# Muon (Optim)

> `@Kit.Optim.Engine.Muon`: Matrix-orthogonalized momentum optimizer (Muon) using 5-step quintic Newton-Schulz polar decomposition for 2D weight matrices with single-buffer momentum and automatic 1D fallback.

## Governance

- Updated parameters keep their own dtype.
- `MuonConfig` implements `HasValidator`: `learningRate` finite and positive (`OPT0401`), `momentum` in `[0, 1)` (`OPT0402`), `weightDecay` finite and non-negative (`OPT0403`), `nsSteps` in `[1, 20]` (`OPT0404`). `validateMuon` reports the breaches, and `apply` enforces the same rules and refuses an invalid configuration.

## Exports

- `MuonConfig`
- `MuonState`
- `DEFAULT`
- `validateMuon`
- `emptyState`
- `newtonSchulz`
- `apply`

### Governance

- The norm in the Newton-Schulz step reads `Elementary.sqrt`, so an undefined gradient gives an undefined norm.

## Grill Log
- **Q:** Why use 5-step quintic Newton-Schulz (`a=3.4445, b=-4.7750, c=2.0315`) instead of full SVD per step?
  **A:** Five matrix-multiplication iterations equalize singular values to `~1.0` using pure GEMMs with zero eigensolver overhead, while tracking only one momentum buffer per parameter (half the optimizer state of AdamW). For rank-1 parameters (norms/biases), Muon falls back cleanly to standard decoupled momentum updates. _Rationale:_ frontier-scale sample efficiency and 50% optimizer memory reduction. _Rejected:_ running full SVD on every parameter at every step. **RESOLVED**
- **Q:** Why does an updated parameter keep its own dtype? **A:** A step should not change a model's precision as a side effect. The update is computed and stored in the parameter's dtype. _Rationale:_ reduced-precision parameters stay reduced-precision after training steps. _Rejected:_ promoting every parameter to the configured dtype. **RESOLVED**
- **Q:** Why do `validateMuon` and `apply` share one validator? **A:** Each breach has a stable rule code, and inspection and enforcement report the same findings. _Rationale:_ one schema serves both callers. _Rejected:_ checking the fields only inside `apply`, which would hide breaches from inspection. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]] · [[test/Kit/TrainingSemanticsTest]]
