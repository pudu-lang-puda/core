# `Kit.Distributed`

**Layer 12 — Distributed Computing** · `Requires: core, tensor, nn`

> Collective communication primitives, 3D process grids, data-parallel gradient averaging, Column/Row tensor parallelism, and 1F1B pipeline schedules.

## Formulation

For a two-layer MLP sharded across $P$ tensor-parallel ranks, column-sharded $W_1 = [W_1^{(1)} \mid \dots \mid W_1^{(P)}]$ and row-sharded $W_2 = [W_2^{(1)}; \dots; W_2^{(P)}]$ recover the exact single-device output via one `AllReduce(Sum)`:

$$
Y = \sum_{p=1}^{P} \sigma\!\left(X W_1^{(p)}\right) W_2^{(p)}
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Config` | `Topology` | `ProcessGrid` ($\text{DP} \times \text{TP} \times \text{PP}$), `ReduceOp` |
| `Schemas` | `Topology` | World-size and parallelism grid validation schemas |
| `Collectives` | `Comm` | `allReduce`, `broadcast`, `allGather` |
| `Parallel` | `Sharding` | `dataParallelAverage`, `columnParallelLinear`, `rowParallelLinear`, 1F1B schedule |
