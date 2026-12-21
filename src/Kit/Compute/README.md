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
| `Contracts` | `Backend`, `Precision`, `Reference` | Backend trait (`matmulT`, `rmsNorm`, `swiglu`, `rope`, `sdpaCausal`), formal precision contracts, shared CPU reference |
| `Graph` | `Plan` | Vertical elementwise fusion and peak buffer lifetime estimation |
| `Memory` | `Pool`, `Residency` | Page-aligned bucketed buffer cache, sync events, device-resident buffer ledger and budget enforcement |
| `Schemas` | `Pool` | Boundary validation schemas for `PoolConfig` |
| `Dispatch` | `Runtime`, `Diagnostics` | Backend registry, capability negotiation, `explainSelection`, dispatch telemetry and fallback auditing |
