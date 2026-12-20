---
type: changelog
tags: [changelog]
aliases: [Changelog, Ledger]
---

# Changelog

Dated ledger of logic deltas. Newest first. Each entry names the units it touches and the decision it follows, if any.

## 2026-12-20

- **Layer 10 Inference and Generation (`inference`).** Added `Kit.Inference` (zero dependency on `training`) with `GenerationConfig`, dedicated `Schemas.Generation`, `Sampler` (repetition penalty, structured whitelist constraints, temperature, top-k, top-p), paged LRU `PrefixCache`, and `Generator` (prefill + incremental KV-cache decode, streaming cancellation, beam search, and exact-parity speculative decoding) with `InferenceTest`.
- **Layer 9 Model Architectures (`arch`).** Added `Kit.Arch` covering RoPE (Default, Linear, Dynamic, YaRN), Grouped-Query Attention with causal and sliding-window masking, unified Transformer family (GPT, Llama, Mistral, Qwen2, Gemma, BERT, T5) with KV-cache parity, Vision (ViT, ResNet, MobileNetV2), Audio (Whisper Conv1d stem + sinusoidal positions), Multimodal (CLIP contrastive logits), Diffusion (DDIM scheduler + VAE scaling), and RL (GAE + PPO) with `ArchTest`.
- **Layer 8 Training and Evaluation (`training`).** Added `Kit.Training` with `TrainerConfig`, dedicated `Schemas.Options`, dynamic `GradScaler`, `Eval` metrics (perplexity, accuracy, precision, recall, F1, MSE, MAE), early-stopping hooks, and full `Trainer.fit` / `Trainer.evaluate` loop with gradient accumulation, clipping, LR scheduling, and `noGrad` validation.
- **Layer 7 Model Infrastructure (`safetensors`, `quantization`, `models`).** Activated `Kit.Safetensors` (100 MB bounded headers, exact tiling validation, 8-byte aligned archive codec), `Kit.Quantization` (Int8 symmetric, Affine 4-bit, NF4 normal-quantile codebook, double quantization, quantized matmul), and `Kit.Models` (architecture config schemas, artifact catalog, key remapping, tied weights, and checkpoints) with `ModelInfraTest`.
- **Layer 6 Data and Tokenizers units.** Activated `tokenizers` (`Kit.Tokenizers`: normalizers, pre-tokenizers, BPE/WordPiece/Unigram subword models, dedicated `Schemas.Spec`, and batching pipeline) and `data` (`Kit.Data`: CSV/JSONL/Parquet inspection, FNV-1a checksums, columnar tables with validity bitmaps, index-view datasets, Fisher-Yates shuffle, batch collation, and image preprocessing) with `DataTokenizersTest`.
- **Compute execution graph, memory pool, and Apple Silicon Metal backend.** Added `Kit.Compute.Graph.Plan` (vertical elementwise fusion and peak memory estimation), `Kit.Compute.Memory.Pool` (page-aligned caching allocator and stream sync events), `Kit.Compute.Schemas.Pool`, and activated `compute-metal` (`Kit.Metal.Config.Options`, `Kit.Metal.Schemas.Options`, `Kit.Metal.Shaders.Library`, `Kit.Metal.Backend.Metal`) with CPU/Metal numerical parity tests in `ComputeTest`.
- **Forward-mode AD and autograd execution controls.** Added `Kit.Autograd.Engine.Forward` (dual tensors and JVP) and `Kit.Autograd.Engine.Control` (`noGrad`, gradient hooks, activation checkpointing, and custom VJP) with fact-record tests in `AutogradTest`.
- **Vectorized optimizer kernels and Layer 1 numeric primitives.** Replaced scalar array-push loops in `Kit.Optim.Engine.Optimizers` with vectorized `Std.Lanes` kernels across all ten optimizers; added `Kit.Tensor.Ops.Decomp` (Cholesky, LU, QR, solve, det, inv, norms, trace, outer), `Kit.Tensor.Ops.Stats` (mean, variance, std, median, quantile, covariance, correlation, argmax/argmin), `Kit.Tensor.Ops.Signal` (Hann/Hamming windows, radix-2 FFT/DFT, IFFT, STFT, mel filterbanks, log-mel spectrogram), and `Kit.Tensor.Sparse.Csr` (CSR sparse matrices, SpMV, SpMM).
- **Generic validation enforcement, `derives`, and public JSDoc.** Extended `Kit.Core.Validation.Provider` with `isValid`, `failures`, `enforce`, `validateAll`, and `enforceAll` over `HasValidator` so domain modules never duplicate runner boilerplate; adopted `derives Show, Ord, Encode, Decode` across pure data records and closed enums in core, metrics, compute, cpu, and optim; documented public APIs with JSDoc tags.
- **Public namespace migration to `Kit`.** Migrated the package root from `Ai` to `Kit` (`pudu.toml`, `units.toml`, `src/Kit.pudu`, `src/Kit/*`, `test/Kit/*`, `tools/Dag/*`, `examples/Quickstart.pudu`, and mirrored `wiki/src/Kit/*`), renamed `AiError` to `KitError`, and renamed `Kit.Nn.Modules.Kit` to `Kit.Nn.Modules.Module`.
- **Autograd, Neural Networks, and Optimizers units.** Activated `autograd` (`Kit.Autograd`), `nn` (`Kit.Nn`), and `optim` (`Kit.Optim`) units with tape-recorded reverse-mode differentiation, gradient checking, layers, losses, attention, recurrent cells, schedules, clipping, parameter groups, and ten optimizer algorithms.

## 2026-12-16

- **Shared callback aliases.** Function types are named once in `Kit.Core.Functions.Callback` (`Callback`, `CallbackOf`, `Thunk`, `Transform`, `Combine`, `Mapper`, `Equality`, `Pairwise`, `Predicate`, `Projection`, `KeyOf`, `Opener`). Validation rules, elementwise kernels, reducers, and the random stream import the aliases; no signature spells an arrow type inline. The core tiers now start at Functions. See [[src/Kit/Core/Functions/Callback]] and the law in [[grammar/pudu]].
- **Matmul non-finite propagation and error surfacing.** The row path no longer skips zero factors, so a zero factor against infinity yields NaN on both kernel paths. A failed dot, axpy, filled block, or run slice returns an `KitError` (`ShapeMismatch`, `InvalidArgument`, or `OutOfBounds`) instead of a silent zero or empty run. Regression facts `rowsNan` and `dotsNan` are in TensorTest. See [[src/Kit/Tensor/Ops/Linalg]].
- **64-bit saturation bounds.** Int64 saturates at 9223372036854774784 and UInt64 at 18446744073709549568, the largest binary64 values not above each maximum, so saturation never leaves the range. Facts `int64` and `uint64` are in CoreTest. See [[src/Kit/Core/Numeric/Precision]].
- **Initial foundation.** Units `core`, `random`, `metrics`, `tensor`, `compute`, `compute-cpu`, and `entry` are active. Core supplies errors, dtypes, shapes, devices, precision, and validation rules. Random supplies seeded SplitMix64 streams. Metrics supplies memory accounting by category. Tensor supplies strided storage, views, construction, elementwise, reduction, linear algebra, and joins. Compute supplies the backend contract and the refusing runtime. The CPU backend serves the host over packed binary64 lanes. The entry exposes `version`, `runtime`, and `capabilities`. See [[decisions/ADR-0002-binary64-lane-storage]] and [[decisions/ADR-0005-refuse-before-guess]].
- **Dependency gate with folder tiers.** `tools/Dag.pudu` reads `units.toml` and the source imports, and reports DAG001 to DAG013. Folders inside a unit are dependency tiers, gated by DAG012 and DAG013. See [[decisions/ADR-0001-single-package-internal-units]] and [[decisions/ADR-0003-folder-tiers]].
- **Layered folder restructure.** Source is arranged in folders that are layers and tiers: `Kit.Core` with Constants, Errors, Validation, Types, Platform, Numeric; `Kit.Tensor` with Storage, Layout, Construct, Ops, Compose; `Kit.Compute` with Contracts and Dispatch; `Kit.Cpu` with Constants, Config, Backend.
- **Internal fluent validation.** Validators are built with schema and check over the external validator package, exported as validateX, and enforced to `KitError`. See [[decisions/ADR-0004-internal-fluent-validation]].
- **CPU options validator.** The CPU backend's worker count is bounded from 1 to 256 and refused with code AI0301 outside that range.

## Referenced by

- [[00-INDEX]]
- [[handoffs/2026-12-16-foundation|Foundation handoff]]
