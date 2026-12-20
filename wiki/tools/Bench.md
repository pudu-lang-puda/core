---
type: tool
path: "@root/tools/Bench.pudu"
fidelity: Active
subsystem: "[[Benchmarks]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [tool, benchmark, performance]
---

# Bench

> `@Tools.Bench`: Deterministic native benchmark harness exercising core ML/AI workloads (dense matmul, online-softmax GQA, FFT/log-mel, 4-bit/GPTQ quantization, BPE tokenization, and 2-layer Transformer forward/backward) with verifiable numerical checksums.

## Grill Log
- **Q:** Why report deterministic operation counts and numerical checksums in `Bench.pudu`?
  **A:** Allows `pudu run tools/Bench.pudu` to run cleanly inside CI and local developer terminals as a reproducible performance and correctness regression harness without external benchmarking frameworks. **RESOLVED**
