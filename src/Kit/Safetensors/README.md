# `Kit.Safetensors`

**Layer 7 — Model Infrastructure** · `Requires: core, tensor`

> Bounded, memory-safe Safetensors serialization with strict contiguous offset tiling and 8-byte little-endian binary wire headers.

## Security Invariant

Every archive header length $H$ and sorted tensor offset interval $[b_i, e_i)$ must satisfy:

$$
2 \le H \le 10^8, \quad H \equiv 0 \pmod 8, \quad b_0 = 0, \quad b_{i+1} = e_i, \quad e_{n-1} = B_{\text{data}}
$$

Duplicate keys, gaps, overlaps, and `u64` length overflows are rejected prior to buffer materialization.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Format` | `Header` | `TensorEntry`, `HeaderMeta`, `MAX_HEADER_BYTES`, exact offset tiling validation |
| `Schemas` | `Header` | Duplicate-key and metadata boundary validation schemas |
| `Codec` | `Archive` | `writeArchive`, `readArchive`, 8-byte LE `encodeWireHeader` / `decodeWireHeader` |
