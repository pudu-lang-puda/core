---
type: architecture
tags: [architecture, capabilities, backends, roadmap]
---

# Backend Capabilities, Compatibility, and Limitations

> Authoritative capability matrix for `@pudu-lang-puda/core` (`Kit.*`, release `0.1.0`).

## 1. Execution Backends

| Backend | Unit | Target Platform | Storage Representation | Vectorization / Shaders | Status |
|---|---|---|---|---|---|
| Native CPU | `Kit.Cpu` | macOS (ARM64/x86_64), Linux (x86_64/ARM64) | Packed `binary64` lanes (`Std.Lanes`, 8 bytes/element physical) | SIMD lane kernels with batch-hoisted slices and paired-row matmul | Active |
| Apple Metal | `Kit.Metal` | macOS (Apple Silicon unified memory) | Unified-memory page-aligned metadata + `binary64` lanes | MSL shader catalog; currently executes in `ReferenceSimulation` mode on CPU (`available: false` until native GPU dispatch) | ReferenceSimulation |

## 2. Dtype Support Matrix

| DType | Storage & Metadata | Arithmetic / Matmul | Autograd | Quantization / Serialization |
|---|---|---|---|---|
| `Bool` | Full | Comparisons, masking, logical ops | Non-differentiable | Safetensors `BOOL` |
| `Int8`..`Int64`, `UInt8`..`UInt64` | Full (checked saturation) | Indexing, gather, scatter, elementwise | Non-differentiable | Safetensors `I8..I64`, `U8..U64`, Int8 symmetric quant |
| `Float16`, `BFloat16` | Full | Widened `binary64` compute lanes | Supported | Safetensors `F16`/`BF16`, GGUF `F16` |
| `Float32`, `Float64` | Full | Native packed `binary64` SIMD lanes | Full (arbitrary order + JVP) | Safetensors `F32`/`F64`, GGUF `F32` |
| `Complex64`, `Complex128` | Metadata + FFT real/imag pairs | Radix-2 FFT / DFT / IFFT / STFT | Real/imag split | Interchange metadata |

## 3. Supported Model Families & Modalities

- **Language & Sequence Models**: GPT, Llama, Mistral (sliding window), Qwen2 (QKV bias), Gemma (shifted RMSNorm + embedding scale), BERT (bidirectional), T5 (logarithmic relative position buckets), differentiable `Trainable` causal Transformer LM, Multi-Head Latent Attention (MLA), fine-grained MoE with auxiliary-loss-free load balancing, Mamba-2 State Space Duality (SSD), and Gated DeltaNet.
- **Optimization & Quantization**: All 10 vectorized standard optimizers + Muon (5-step quintic Newton-Schulz matrix orthogonalization); Int8, Affine4, NF4, double quantization, GPTQ Hessian compensation, blockwise FP8 (`E4M3`/`E5M2`), OCP `MXFP4` (`E2M1` + `E8M0`), and Walsh-Hadamard outlier rotation.
- **Vision**: ViT patch embedding, ResNet residual block, MobileNetV2 inverted residual block, global average pooling.
- **Audio & Multimodal**: Log-mel spectrogram, Conv1d downsampling audio stem, contrastive CLIP logits.
- **Diffusion & RL**: Linear-beta DDIM noise schedule & step, VAE `0.18215` scaling, sinusoidal timestep embedding + UNet2D skip block, GAE-lambda, PPO clipped surrogate, DPO preference loss, GRPO group-relative advantages.
- **Serving & Fine-Tuning**: Paged LRU `PrefixCache`, continuous dynamic batching `Scheduler` with priority preemption, speculative decoding, beam search, constrained sampling, LoRA/QLoRA merge/unmerge, DP/TP/1F1B distributed primitives.

## 4. Known Scope Boundaries & Future Roadmap

- **Native GPU command-buffer FFI**: `Kit.Metal` provides the complete Apple Silicon configuration, shader library, unified-memory buffer pool, and CPU-parity execution contract; direct Metal command-queue FFI dispatch activates once the Pudu compiler exposes native Objective-C/Metal FFI bindings.
- **Multi-node network transport**: `Kit.Distributed` implements deterministic single-process simulation of `AllReduce`, `Broadcast`, `AllGather`, DP averaging, Column/Row TP, and 1F1B schedules; socket/RDMA transport binds cleanly behind the same collective contracts.
- **Sub-byte packed storage**: `Kit.Quantization` and `Kit.Interop.Gguf` implement exact bit-grid quantization, NF4 codebooks, double quantization, GPTQ Hessian compensation, and 32-weight `Q4_0` decoding over Pudu integer/lane arrays.
