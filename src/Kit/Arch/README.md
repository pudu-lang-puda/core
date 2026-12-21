# `Kit.Arch`

**Layer 9 — Model Architectures** · `Requires: core, random, tensor, compute, autograd, nn, models`

> Frontier sequence, vision, audio, multimodal, diffusion, and reinforcement-learning model architectures.

## Formulation

Online-softmax Grouped-Query Attention updates running row maximum $m$, normalizer $d$, and packed `Lanes` output accumulator $\mathbf{o}$ in $O(1)$ extra memory per query row:

$$
m' = \max(m, s), \qquad d' = e^{m - m'} d + e^{s - m'}, \qquad \mathbf{o}' = e^{m - m'}\mathbf{o} + e^{s - m'}\mathbf{v}
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Blocks` | `Rope`, `Attention`, `LatentAttention`, `Moe`, `StateSpace` | Default/Linear/Dynamic/YaRN RoPE, SIMD online GQA, MLA, MoE (aux-loss-free), Mamba-2 SSD, Gated DeltaNet |
| `Language` | `Transformer`, `RuntimeForward`, `Bert`, `Trainable` | GPT/Llama/Mistral/Qwen2/Gemma/BERT/T5 cached forward, runtime-dispatched execution, differentiable causal LM |
| `Modalities` | `Vision`, `AudioClip`, `DiffusionRl` | ViT, ResNet, MobileNetV2, audio Conv1d stem, CLIP, DDIM, UNet2D, Flow Matching, GAE, PPO, DPO, GRPO |
