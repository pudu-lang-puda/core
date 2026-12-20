# `Kit.Nn`

**Layer 5 — Neural Primitives** · `Requires: core, tensor, autograd, random`

> Pure functional neural network modules, parameter stores, initialization schemes, layers, attention, recurrences, and differentiable loss functions.

## Formulation

Every module $M = (\theta, f)$ separates immutable parameter storage (`Store`) from execution on an autograd `Pass`:

$$
(\text{Pass}_{k+1}, y) = f(\text{Pass}_k, x; \theta)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Init` | `Schemes` | `Zeros`, `Ones`, `FanInUniform`, `GlorotUniform`, `StandardNormal` |
| `State` | `Store` | Named parameter `Store`, freezing, `selectPrefix`, SIMD `emaUpdate`, `gradientsOf` |
| `Losses` | `Regression`, `Classification`, `Sequence`, `Metric` | MSE, MAE, Huber, `varianceRegularization`, CE, BCE, KL, CTC, Contrastive, Triplet |
| `Modules` | `Module`, `Compose` | `Module`, `Pass`, `withTape`, `sequential`, `residual`, `parallel` |
| `Layers` | `Linear`, `Embedding`, `Conv`, `Pool`, `Norm`, `Activation`, `Dropout`, `Patches` | Dense, lookup, Conv1D/2D/3D, pooling, Layer/RMS/Group/BatchNorm, activations |
| `Attention` | `Attention` | Differentiable multi-head self-attention and pre-norm transformer block |
| `Recurrent` | `Recurrent` | Differentiable LSTM and GRU sequence cells |
