# `Kit.Random`

**Layer 0 — Foundation** · `Requires: core`

> Stateless, deterministic pseudorandom number streams for reproducible numerical experiments.

## Formulation

Each draw advances an explicit state $s_k \mapsto (s_{k+1}, u_k)$ via SplitMix64 mixing and Box–Muller Gaussian transforms:

$$
z_0 = \sqrt{-2 \ln u_1}\cos(2\pi u_2), \qquad u_1, u_2 \sim \mathcal{U}(0, 1)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Sources` | `Stream` | Seeded `Stream`, `nextBits`, `uniform`, `between`, `normal` |
