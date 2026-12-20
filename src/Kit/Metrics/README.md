# `Kit.Metrics`

**Layer 0 — Foundation** · `Requires: core`

> Deterministic resource accounting, categorized memory ledgers, and structured execution traces.

## Invariant

For every memory category $c \in \mathcal{C}$, live allocation balance $B_c$ and peak watermark $P_c$ satisfy:

$$
0 \le B_c(t) \le P_c(t) = \max_{\tau \le t} B_c(\tau)
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Accounting` | `Memory` | Category-tagged byte ledgers, peak watermarks, counters, trace events |
