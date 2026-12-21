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
| `Losses` | `Regression`, `Classification`, `Sequence`, `Metric`, `Functional`, `Ranking` | MSE, MAE, Huber, SmoothL1, CE, NLL, BCEWithLogits, Poisson/Gaussian NLL, KL, CTC, Contrastive, Triplet, Hinge, CosineEmbedding, MultiMargin, Focal |
| `Modules` | `Module`, `Compose` | `Module`, `Pass`, `withTape`, `sequential`, `residual`, `parallel` |
| `Layers` | `Linear`, `Embedding`, `Conv`, `ConvExt`, `Pool`, `Norm`, `Activation`, `Dropout`, `DropoutExt`, `Patches`, `Functional`, `FunctionalExt`, `Spatial`, `GridAndPool`, `Volumetric3d` | Dense, bilinear, `embeddingBag`, Conv1D/2D/3D, ConvTranspose1D/2D/3D, 1D/2D/3D pooling/unpooling, `dropout1d/2d/3d`/`alphaDropout`, `affineGrid2d`/`gridSample2d` |
| `Attention` | `Attention` | Differentiable multi-head self-attention and pre-norm transformer block |
| `Recurrent` | `Recurrent`, `Cells` | Differentiable LSTM/GRU sequence cells and stateless `rnnCell`/`gruCell`/`lstmCell` |
