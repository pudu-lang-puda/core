# `Kit.Peft`

**Layer 11 — Parameter-Efficient Fine-Tuning** · `Requires: core, random, tensor, nn, quantization`

> Generic trait-keyed `ParameterAdapter` provider, Low-Rank Adaptation (LoRA) and QLoRA adapters, base-weight freezing, explicit-gradient AdamW training, exact merge/unmerge parity, and standalone adapter persistence.

## Formulation

A frozen base weight matrix $W_0 \in \mathbb{R}^{d_{\text{in}} \times d_{\text{out}}}$ is adapted via low-rank factors $A \in \mathbb{R}^{d_{\text{in}} \times r}$ and $B \in \mathbb{R}^{r \times d_{\text{out}}}$ ($r \ll \min(d_{\text{in}}, d_{\text{out}})$):

$$
W_{\text{merged}} = W_0 + \frac{\alpha}{r}\, A B
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Lora` | Rank $r$, scaling $\alpha$, target module filters, base-freeze toggle |
| `Schemas` | `Lora` | Boundary validation schemas for `LoraConfig` |
| `Adapters` | `Lora` | Attachment, base freezing, forward pass, `merge`/`unmerge`, QLoRA, `bundleToStore`/`storeToBundle`, `parameterStats` |
| `Adapters` | `Provider` | Generic `ParameterAdapter` trait, `AdapterErrors`/`AdapterResults` templates, `apply`/`mergeAll`/`unmergeAll`/`verifyMergeParity`/`statsFor` |
| `Adapters` | `Trainer` | Explicit-gradient `loraLinearGrad`, `loraCrossEntropyGrad`, gradient accumulation, clipping, decoupled `loraAdamWStep` |
