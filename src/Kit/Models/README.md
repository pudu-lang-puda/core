# `Kit.Models`

**Layer 7 — Model Infrastructure** · `Requires: core, tensor, nn, optim`

> Architecture configuration schemas, artifact catalog, canonical weight-key remapping, and JSON-portable training checkpoints.

## Contract

Every `ModelConfig` enforces head divisibility (`hiddenSize % numHeads == 0` and `numHeads % numKvHeads == 0`) before weight allocation or checkpoint restoration.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Spec` | `ArchFamily`, `ModelConfig`, `headDim`, `kvGroups` |
| `Schemas` | `Config` | Architectural dimension and GQA divisibility schemas |
| `Registry` | `Catalog` | Artifact metadata registry, key renaming, tied-weight aliasing |
| `Checkpoint` | `State` | `save`, `restoreStore`, portable `toJson` / `fromJson` checkpoint persistence |
