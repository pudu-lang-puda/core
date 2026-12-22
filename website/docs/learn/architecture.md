---
title: "Architecture"
description: "How the package is divided into units, which units may use which, and how the dependency check keeps it that way."
level: "background"
---

# Architecture

The package is a single library organized into units. A unit is a group of modules under one prefix, such as `Kit.Tensor`. Each unit has a single responsibility and a declared list of the units it uses, and each has its own pages in the [API reference](../reference.md).

## Why the package is divided

Numerical code tends to drift toward everything depending on everything else. The optimizer reaches into the model, the tokenizer reaches into the trainer, and before long no part can be read or tested alone. Here the direction of dependency is fixed. The tensor knows nothing of gradients, gradients know nothing of training, and training knows nothing of text generation. A unit can therefore be understood from itself and from the units listed beside it in the table below.

The units ship together as one package, so there is one version to install and nothing to line up.

## What a unit declares

Every unit has an entry in `units.toml`. The entry names the module prefix, the area the unit belongs to, the units it always requires, the packages it uses from outside the repository, and the operating system it is limited to, if any. It also lists the folders of the unit in order.

That order matters. A module may import from its own folder and from the folders listed before it. The folders of the tensor unit are `Storage`, `Layout`, `Construct`, `Ops`, `Compose`, and `Sparse`, so an operation in `Ops` may use the views in `Layout`, while a module in `Storage` may not use an operation.

## How it is checked

The program `tools/Dag.pudu` reads `units.toml` and every import under `src/`. It reports an error for a cycle, for an import the manifest does not declare, and for an import that runs against the declared order. Continuous integration runs it on every change. From a checkout:

```bash
pudu run tools/Dag.pudu check
```

## The units

| Unit | Module | Area | Requires | Purpose |
| --- | --- | --- | --- | --- |
| [core](../api/core/) | `Kit.Core` | Foundation | none | Shared function types, errors, dtypes, shapes, devices, precision, versions, and validation rules |
| [random](../api/random/) | `Kit.Random` | Foundation | core | Seeded, reproducible random streams |
| [metrics](../api/metrics/) | `Kit.Metrics` | Foundation | core | Counters, memory accounting by category, and trace events |
| [tensor](../api/tensor/) | `Kit.Tensor` | Numerical primitives | core, random | Strided tensors, views, broadcasting, and the reference kernels |
| [compute](../api/compute/) | `Kit.Compute` | Execution abstractions | core, tensor | Backend contract, capability negotiation, execution graphs, memory pools, and the backend registry |
| [compute-cpu](../api/compute-cpu/) | `Kit.Cpu` | Hardware backends | core, tensor, compute | Native CPU backend over packed binary64 lanes |
| [compute-metal](../api/compute-metal/) | `Kit.Metal` | Hardware backends | core, tensor, compute | Apple Silicon Metal GPU backend with unified memory and MSL kernel library |
| [autograd](../api/autograd/) | `Kit.Autograd` | Differentiation | core, tensor | Tape-recorded reverse-mode differentiation, differentiable to any order, with gradient checking |
| [nn](../api/nn/) | `Kit.Nn` | Neural primitives | core, tensor, autograd, random | Modules, layers, parameters, and state dictionaries |
| [optim](../api/optim/) | `Kit.Optim` | Neural primitives | core, tensor, nn | Optimizers, parameter groups, schedulers, and gradient clipping |
| [tokenizers](../api/tokenizers/) | `Kit.Tokenizers` | Data | core | Byte-level BPE, WordPiece, and Unigram tokenizers with normalizers, pre-tokenizers, and batching |
| [data](../api/data/) | `Kit.Data` | Data | core, random, tensor | Datasets, index-view transforms, data loaders, columnar tables, CSV/JSONL/Parquet parsing, and preprocessing |
| [safetensors](../api/safetensors/) | `Kit.Safetensors` | Model infrastructure | core, tensor | Safetensors reading and writing with bounded, validated headers and exact offset tiling |
| [quantization](../api/quantization/) | `Kit.Quantization` | Model infrastructure | core, tensor | Symmetric Int8, affine 4-bit, and NF4 quantization with double quantization and quantized matmul |
| [models](../api/models/) | `Kit.Models` | Model infrastructure | core, tensor, nn, optim | Model configuration schemas, artifact catalog, weight key remapping, and checkpoint persistence |
| [training](../api/training/) | `Kit.Training` | Training | core, random, tensor, autograd, nn, optim, data | Training and evaluation loops, gradient accumulation, dynamic GradScaler, early stopping, and metrics |
| [arch](../api/arch/) | `Kit.Arch` | Architectures | core, random, tensor, compute, autograd, nn, models | Transformer language models (GPT, Llama, Mistral, Qwen2, Gemma, BERT, T5), Vision, Audio, Multimodal, Diffusion, and RL |
| [research](../api/research/) | `Kit.Research` | Architectures | core, random, tensor, nn | Probabilistic/Bayesian ML, Graph & Equivariant Neural Networks, SSL/RL/MAML/EWC/Causal ML, and Fourier Neural Operators |
| [inference](../api/inference/) | `Kit.Inference` | Inference | core, random, tensor, nn, models, arch | Autoregressive prefill/decode, KV prefix caching, top-k/top-p/beam/speculative decoding, and streaming generation |
| [peft](../api/peft/) | `Kit.Peft` | Fine-tuning | core, random, tensor, nn, quantization | LoRA and QLoRA parameter-efficient fine-tuning with merge/unmerge and independent adapter persistence |
| [distributed](../api/distributed/) | `Kit.Distributed` | Distributed computing | core, tensor, nn | Collectives (AllReduce, Broadcast, AllGather, ReduceScatter), data parallelism, tensor parallelism, and 1F1B pipeline schedules |
| [interop](../api/interop/) | `Kit.Interop` | Interoperability | core | GGUF header/Q4_0 codec, portable computation graph IR validation, and safe artifact bundle verification |
| [apps](../api/apps/) | `Kit.Apps` | Applications | core, nn, tokenizers, models, inference | Vector retrieval, embeddings similarity, text-generation and RAG pipelines, and tool-using agent loops |
| [entry](../api/entry/) | `Kit` | Entry | core, compute, compute-cpu | The package entry: version, the default runtime, and capability reports |

## Where to go next

- [Backends](backends.md) describes the units that run the kernels on a CPU and on an Apple GPU.
- [Contributing](../community/contributing.md) lists every check that a change has to pass.
