# `Kit.Inference`

**Layer 10 — Inference & Serving** · `Requires: core, random, tensor, nn, models, arch`

> Autoregressive KV-cached decoding, constrained sampling, paged LRU prefix caching, chunked-prefill continuous dynamic batching, compression, and production monitoring.

## Formulation

Distribution shift between baseline histogram $p$ and live serving histogram $q$ is quantified via the Population Stability Index (PSI):

$$
\text{PSI}(p, q) = \sum_{i=1}^{B} (q_i - p_i)\ln\!\left(\frac{q_i}{p_i}\right)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Generation` | Decoding strategy, temperature, top-$k$, top-$p$, repetition penalty, beam width |
| `Schemas` | `Generation` | Boundary validation schemas for `GenerationConfig` |
| `Sampling` | `Sampler` | Deduplicated repetition penalty, whitelist constraints, nucleus sampling, `logProbs` |
| `Cache` | `Prefix` | Paged block-hashed LRU KV prefix cache |
| `Batching` | `Scheduler` | Iteration-level continuous dynamic batching, chunked prefill, priority preemption |
| `Engine` | `Generator` | Prefill/decode loop, streaming cancellation, beam search, speculative decoding |
| `Serving` | `Production` | `magnitudePrune`, `distillationLoss`, p50/p95/p99 `latencySummary`, `detectDrift`, `routeRequest` |
