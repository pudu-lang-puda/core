# `Kit.Training`

**Layer 8 — Training & Evaluation** · `Requires: core, tensor, autograd, nn, optim, data`

> End-to-end training and evaluation loops, dynamic loss scaling, early stopping, experiment tracking, hyperparameter optimization, and multi-task benchmark harnesses.

## Formulation

Upper Confidence Bound (UCB) hyperparameter acquisition selects the next candidate $\mathbf{x}^*$ balancing surrogate performance $\hat{\mu}(\mathbf{x})$ and exploration distance $d_{\min}(\mathbf{x})$:

$$
\mathbf{x}^* = \arg\max_{\mathbf{x} \in \mathcal{C}} \left( \hat{\mu}(\mathbf{x}) + \beta\, d_{\min}(\mathbf{x}) \right)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Options` | `TrainerConfig` epochs, accumulation steps, clipping, mixed precision |
| `Schemas` | `Options` | Boundary validation schemas for `TrainerConfig` |
| `Precision` | `Scaler` | Dynamic `GradScaler` overflow detection, backoff, and growth recovery |
| `Metrics` | `Eval` | Perplexity, accuracy, precision, recall, F1, MSE, MAE |
| `Callbacks` | `Hooks` | Early-stopping patience monitor and lifecycle hooks |
| `Engine` | `Trainer` | `fit` and `noGrad` `evaluate` loops with gradient accumulation |
| `Ops` | `Experiment` | `ExperimentRun` ledger, `ucbSuggest` HPO, `summarizeHarness` |
