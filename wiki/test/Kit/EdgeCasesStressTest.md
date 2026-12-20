---
type: test
path: "@root/test/Kit/EdgeCasesStressTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, stress, edge-cases, security, stability]
---

# EdgeCasesStressTest

> `@Test.Kit.EdgeCasesStressTest`: Real-world adversarial, numerical-stability, and stress edge cases across attention online softmax, safetensors security, GPTQ dead channels/outliers, BPE Unicode/empty text, continuous batching forced preemption, and numerical degeneracy.

## Grill Log
- **Q:** What real-world production failure modes does this suite guard against?
  **A:** (1) Online softmax extreme logits (`±1000`), all-masked rows (the `0/0 = NaN` trap), and strict sliding-window isolation; (2) Safetensors adversarial `0xFFFFFFFFFFFFFFFF` header overflow, duplicate tensor keys, overlapping offset aliasing, unaligned headers, and truncated wire frames; (3) GPTQ dead/zero-Hessian channels and `100x` outlier activations; (4) BPE empty string, whitespace-only, and multi-byte UTF-8/emoji inputs; (5) Continuous batching forced preemption of lowest-priority running requests followed by starvation-free re-admission; (6) Dynamic `GradScaler` NaN/Inf backoff & growth recovery and repeated-eigenvalue `eigh` orthogonality (`V^T V = I`). **RESOLVED**
