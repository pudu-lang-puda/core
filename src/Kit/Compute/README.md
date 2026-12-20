# `Kit.Compute`

**Layer 2 — Execution Abstractions** · `Requires: core, tensor`

> Hardware-agnostic backend contracts, vertical graph fusion, page-aligned caching memory pools, and capability dispatch.

## Formulation

A computation graph $G = (V, E)$ is partitioned into fused stages $\mathcal{F}$ minimizing intermediate HBM traffic, while the allocator serves requests aligned to page granularity $p$:

$$
\text{aligned}(b, p) = \left\lceil \frac{b}{p} \right\rceil p, \qquad \text{active} + \text{cached} \le B_{\max}
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Contracts` | `Backend` | Backend trait, device capabilities, upload/download, kernel contract |
| `Graph` | `Plan` | Vertical elementwise fusion and peak buffer lifetime estimation |
| `Memory` | `Pool` | Page-aligned bucketed buffer cache, fragmentation ratio, sync events |
| `Schemas` | `Pool` | Boundary validation schemas for `PoolConfig` |
| `Dispatch` | `Runtime` | Backend registry, capability negotiation, refusing fallback dispatch |
