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
| `State` | `Store`, `Pruning`, `Utils` | Named parameter `Store`, freezing, `l1Unstructured`/`lnStructured` pruning, Linear/Conv+BN fusion, `parametersToVector`, `padSequence`, `weightNorm`, `clipGradNorm` |
| `Losses` | `Regression`, `Classification`, `Sequence`, `Metric`, `Functional`, `Ranking` | MSE, MAE, Huber, SmoothL1, CE, NLL, BCEWithLogits, Poisson/Gaussian NLL, KL, CTC, Contrastive, Triplet, Hinge, CosineEmbedding, MultiMargin, Focal |
| `Modules` | `Module`, `Compose`, `Containers` | `Module`, `Pass`, `withTape`, `sequential`, `residual`, `parallel`, `ModuleList`, `ModuleDict`, `ParameterList`, `ParameterDict`, `PackedSequence` |
| `Layers` | `Linear`, `Embedding`, `Conv`, `ConvExt`, `Pool`, `Norm`, `Activation`, `Dropout`, `DropoutExt`, `PadOps`, `Patches`, `Functional`, `FunctionalExt`, `FunctionalFinal`, `GradClipExt`, `Spatial`, `GridAndPool`, `Volumetric3d`, `Compat` | Dense, bilinear, `embeddingBag`, Conv1D/2D/3D, ConvTranspose1D/2D/3D, 1D/2D/3D pooling/padding, `softmax2d`, `dropout1d/2d/3d`, `fractionalMaxPool2d`, `adaptiveLogSoftmaxWithLoss`, `multiHeadAttentionForward`, `clipGradValue`, `globalUnstructured` |
| `Attention` | `Attention` | Differentiable multi-head self-attention and pre-norm transformer block |
| `Recurrent` | `Recurrent`, `Cells` | Differentiable LSTM/GRU sequence cells and stateless `rnnCell`/`gruCell`/`lstmCell` |
