---
type: module
unit: optim
tier: Engine
source: src/Kit/Optim/Engine/SecondOrder.pudu
---

# `Kit.Optim.Engine.SecondOrder`

Two-loop recursion L-BFGS quasi-Newton optimizer, Polyak-Ruppert Averaged SGD (`asgdStep`), and functional `lambdaLr` / `multiplicativeLr` schedulers.

## Exports

- `LbfgsState`, `AsgdState`
- `lbfgsInit`, `lbfgsStep`, `asgdStep`
- `lambdaLr`, `multiplicativeLr`

## Grill Log

- **Q**: How does `lbfgsStep` maintain positive-definite curvature updates?
  **A**: Only appends `(s_k, y_k)` to the bounded history when the curvature condition $s_k^\top y_k > 10^{-12}$ holds.

## Referenced by

- [[src/Kit/Optim/README]]
