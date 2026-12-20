# `Kit.Cpu`

**Layer 3 — Hardware Backends (Isolated)** · `Requires: core, tensor, compute`

> Native host CPU backend executing over packed `binary64` SIMD lanes (`Std.Lanes`).

## Execution Model

All dense reductions, elementwise maps, and matrix products lower to contiguous lane vectors with explicit worker-count bounds $1 \le w \le 256$ enforced at configuration time.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Constants` | `Limits` | Worker-count and execution bounds |
| `Config` | `Options` | Validated `CpuOptions` schema (`AI0301`) |
| `Backend` | `Cpu` | `Backend` implementation for `Device.Cpu` |
