---
type: module
path: "@root/src/Kit/Arch/Modalities/DiffusionRl.pudu"
fidelity: Active
subsystem: "[[Architectures]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, arch, diffusion, ddim, rl, ppo]
---

# DiffusionRl

> `@Kit.Arch.Modalities.DiffusionRl`: DDIM noise scheduler, VAE latent scaling, sinusoidal timestep embeddings, Actor-Critic heads, GAE, and PPO clipped surrogate loss.

### Governance

- The standard deviation reads `Elementary.sqrt`, so an undefined element gives an undefined standard deviation.

## Grill Log
- **Q:** What VAE latent scaling factor is used?
  **A:** `VAE_SCALE = 0.18215` (`scaleLatents` multiplies by `0.18215`, `unscaleLatents` divides by `0.18215`). _Rationale:_ standard latent-diffusion unit-variance normalization. _Rejected:_ unscaled latents. **RESOLVED**

## Referenced by
[[test/Kit/ArchTest]]
