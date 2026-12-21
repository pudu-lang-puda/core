# `Kit.Optim`

**Layer 5 — Optimization** · `Requires: core, tensor, nn`

> Vectorized first-order adaptive optimizers, matrix-orthogonalized momentum (Muon), gradient clipping, parameter groups, and learning-rate schedules.

## Formulation

Scalar adaptive rules execute over `Std.Lanes`, while `Muon` orthogonalizes 2D momentum matrices via 5-step quintic Newton–Schulz iterations:

$$
X_{k+1} = 3.4445\,X_k + \left(-4.7750\,A_k + 2.0315\,A_k^2\right) X_k, \qquad A_k = X_k X_k^\top
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Schedule` | `Rates`, `Advanced`, `Compat` | Constant, step, multi-step, polynomial, OneCycle, cosine warm restarts, cyclic, linear decay, `ChainedScheduler`, `SequentialLR`, `SWALR`, and `ReduceLROnPlateau` |
| `Clipping` | `Gradients` | Global-norm, per-tensor-norm, and element-value gradient clipping |
| `Groups` | `Parameters` | Per-group hyperparameter overrides and validation |
| `Engine` | `Optimizers`, `Muon`, `MuonCompat`, `AdvancedOpt`, `SecondOrder`, `Compat`, `FunctionalOptim`, `Hooks` | SGD, Momentum, Adagrad, RMSprop, Adam, AdamW, Adamax, RAdam, NAdam, Adadelta, Rprop, Adafactor, SparseAdam, L-BFGS, ASGD, Lion, LAMB, Muon, SWA, EMA, functional optimizer steps, `OptimizerStateDict`, `LRScheduler`, and lifecycle hooks |
