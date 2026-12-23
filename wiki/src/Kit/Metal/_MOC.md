---
type: moc
path: "@root/src/Kit/Metal"
tags: [moc, metal]
---

# Metal unit

Apple Silicon Metal backend in four tiers: Config, Schemas, Shaders, Backend.

- [[Config/Options]]: Metal runtime options record and 8GB-safe default.
- [[Schemas/Options]]: Dedicated validation schema for `MetalOptions`.
- [[Shaders/Library]]: MSL kernel catalog and 32-thread SIMD-group dispatch grid.
- [[Backend/Metal]]: `Backend` trait implementation with unified-memory handoff and CPU numerical parity.
- [[Backend/Kernels]]: request records and the reference, host, and device kernel tables behind `Metal`.
- [[Backend/Resident]]: decoding steps over device-resident half-precision buffers: row copies, bias, rotary positions, grouped causal attention, and the greedy token choice.
