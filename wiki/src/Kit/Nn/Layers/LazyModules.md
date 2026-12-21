---
type: module
unit: nn
tier: Layers
source: src/Kit/Nn/Layers/LazyModules.pudu
---

# `Kit.Nn.Layers.LazyModules`

Deferred-initialization layer descriptors and materializers (`LazyModuleMixin`, `LazyLinear`, `LazyConv1d`..`3d`, `LazyConvTranspose1d`..`3d`, `LazyBatchNorm1d`..`3d`, `LazyInstanceNorm1d`..`3d`), dimension-specific normalization and classification loss facades (`BatchNorm1d`..`3d`, `SyncBatchNorm`, `BCELoss`, `CrossEntropyLoss`, `KLDivLoss`), and module-level helpers (`factoryKwargs`, `BasePruningMethod`, `DataParallel`, `DistributedDataParallel`).

## Exports

- `FactoryKwargs`, `factoryKwargs`
- `LazyModuleMixin`, `isLazyInitialized`
- `LazyLinear`, `materializeLazyLinear`
- `LazyConv1d`, `LazyConv2d`, `LazyConv3d`, `materializeLazyConv1d`, `materializeLazyConv2d`, `materializeLazyConv3d`
- `LazyConvTranspose1d`, `LazyConvTranspose2d`, `LazyConvTranspose3d`, `materializeLazyConvTranspose1d`, `materializeLazyConvTranspose2d`, `materializeLazyConvTranspose3d`
- `LazyBatchNorm1d`, `LazyBatchNorm2d`, `LazyBatchNorm3d`, `materializeLazyBatchNorm1d`, `materializeLazyBatchNorm2d`, `materializeLazyBatchNorm3d`
- `LazyInstanceNorm1d`, `LazyInstanceNorm2d`, `LazyInstanceNorm3d`, `applyLazyInstanceNorm`
- `BatchNorm1d`, `BatchNorm2d`, `BatchNorm3d`, `createBatchNorm1d`, `createBatchNorm2d`, `createBatchNorm3d`
- `SyncBatchNorm`, `createSyncBatchNorm`, `syncBatchNormForward`
- `BCELoss`, `CrossEntropyLoss`, `KLDivLoss`, `bceLossForward`, `crossEntropyLossForward`, `klDivLossForward`
- `BasePruningMethod`, `applyPruningMethod`
- `DataParallel`, `createDataParallel`, `DistributedDataParallel`, `createDistributedDataParallel`

## Grill Log

- **Q**: How do lazy layer descriptors defer parameter allocation while keeping forward execution pure and deterministic?
  **A**: Each lazy descriptor embeds a `LazyModuleMixin` carrying `name`, `dtype`, `initialized`, and `materialized: Option[Module]`. Calling its `materializeLazy*` function inspects the first sample input's shape to infer `inFeatures` or `inChannels`, draws parameters from the caller's `Stream`, and returns the advanced stream, updated descriptor, and concrete `Module` (or materialized tensors for transposed convolutions). **RESOLVED**
- **Q**: How do `BatchNorm1d`/`2d`/`3d`, `SyncBatchNorm`, and the loss facades avoid duplicating kernel math?
  **A**: Dimension-specific batch-norm facades validate expected tensor geometry and delegate to `Kit.Nn.Layers.Norm.batchNorm`; `SyncBatchNorm` delegates cross-worker moment aggregation to `Kit.Nn.Layers.BatchNormOps`; and `BCELoss`, `CrossEntropyLoss`, and `KLDivLoss` delegate directly to `Kit.Nn.Losses.Classification`. **RESOLVED**
- **Q**: Why does `LazyModules` live in the `Layers` tier?
  **A**: It depends on `Init.Schemes`, `State.Pruning`, `Losses.Classification`, `Modules.Module`, and peer `Layers` modules (`Linear`, `Conv`, `Norm`, `BatchNormOps`, `Compat`), all of which are permitted in `Layers` without crossing into `Attention` or `Recurrent`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
