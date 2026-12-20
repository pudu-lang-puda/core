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

## Grill Log
- **Q:** Why use 5-step quintic Newton-Schulz (`a=3.4445, b=-4.7750, c=2.0315`) instead of full SVD per step?
  **A:** Five matrix-multiplication iterations equalize singular values to `~1.0` using pure GEMMs with zero eigensolver overhead, while tracking only one momentum buffer per parameter (half the optimizer state of AdamW). For rank-1 parameters (norms/biases), Muon falls back cleanly to standard decoupled momentum updates. _Rationale:_ frontier-scale sample efficiency and 50% optimizer memory reduction. _Rejected:_ running full SVD on every parameter at every step. **RESOLVED**

## Referenced by
[[test/Kit/Frontier2026Test]]
