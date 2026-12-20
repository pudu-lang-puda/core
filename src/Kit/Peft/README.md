# `Kit.Peft`

**Layer 11 — Parameter-Efficient Fine-Tuning** · `Requires: core, random, tensor, nn, quantization`

> Low-Rank Adaptation (LoRA) and quantized QLoRA adapters with base-weight freezing, exact merge/unmerge parity, and standalone adapter persistence.

## Formulation

A frozen base weight matrix $W_0 \in \mathbb{R}^{d_{\text{in}} \times d_{\text{out}}}$ is adapted via low-rank factors $A \in \mathbb{R}^{d_{\text{in}} \times r}$ and $B \in \mathbb{R}^{r \times d_{\text{out}}}$ ($r \ll \min(d_{\text{in}}, d_{\text{out}})$):

$$
W_{\text{merged}} = W_0 + \frac{\alpha}{r}\, A B
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Lora` | Rank $r$, scaling $\alpha$, target module filters, quantization toggle |
| `Schemas` | `Lora` | Boundary validation schemas for `LoraConfig` |
| `Adapters` | `Lora` | Attachment, base freezing, forward pass, exact `merge` / `unmerge`, QLoRA |
