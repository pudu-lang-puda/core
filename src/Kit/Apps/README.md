# `Kit.Apps`

**Layer 14 — Applications & Agents** · `Requires: core, nn, tokenizers, models, inference`

> Dense vector retrieval, RAG and generation pipelines, bounded short/long-term agent memory, tool-using loops, and durable multi-agent workflows with human-in-the-loop approval gates.

## Formulation

Dense retrieval ranks indexed documents $\mathbf{d}_i \in \mathbb{R}^D$ against query $\mathbf{q} \in \mathbb{R}^D$ under cosine, dot-product, or negative Euclidean similarity:

$$
\text{sim}_{\cos}(\mathbf{q}, \mathbf{d}_i) = \frac{\mathbf{q}^\top \mathbf{d}_i}{\|\mathbf{q}\|_2 \|\mathbf{d}_i\|_2}
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Retrieval` | `VectorStore` | `VectorIndex` with Cosine, DotProduct, and L2 top-$k$ search |
| `Pipelines` | `Runner` | End-to-end text-generation and retrieval-augmented generation (RAG) pipelines |
| `Agents` | `Loop`, `Orchestrator` | Tool-calling agent loop, `AgentMemory`, durable HITL `WorkflowState`, `AgentMessage` |
