# `Kit.Training`

**Layer 8 — Training & Evaluation** · `Requires: core, random, tensor, autograd, nn, optim, data`

> End-to-end training and checkpoint-resumable evaluation loops, explicit-gradient native trainers, transfer-learning heads, pretrained qualification metrics, dynamic loss scaling, early stopping, experiment tracking, ablation comparison, and UCB hyperparameter optimization.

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
| `Engine` | `Trainer` | `fit`, bit-exact `resumeFit`, and `noGrad` `evaluate` loops with gradient accumulation |
| `Engine` | `FastLinear` | Zero-tape hoisted explicit-gradient Linear, momentum SGD, 2-layer ReLU MLP, checked permutations |
| `Engine` | `Transfer` | Multi-class cross-entropy classification head training and top-1 accuracy evaluation |
| `Ops` | `Experiment` | `ExperimentRun` ledger, `compareRuns` ablation comparison, `ucbSuggest` HPO, `summarizeHarness` |
| `Ops` | `Qualification` | Numerical parity metrics, tolerance gates, JSON qualification reports, `CapabilityMatrix` |
