# `Kit.Quantization`

**Layer 7 — Model Infrastructure** · `Requires: core, tensor`

> Post-training weight quantization across Int8, Affine4, NF4, double quantization, Hessian-compensated GPTQ, blockwise FP8, and OCP MXFP4 with Walsh–Hadamard rotation.

## Formulation

GPTQ minimizes layer output squared error $\|X W^\top - X Q^\top\|_F^2$ using the damped inverse Hessian $H^{-1} = \left(\frac{2}{N} X^\top X + \lambda I\right)^{-1}$ to propagate column quantization residuals:

$$
W_{:, k} \leftarrow W_{:, k} - \frac{w_j - q_j}{[H^{-1}]_{jj}} [H^{-1}]_{jk}, \qquad k > j
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Schemes` | `Types` | Quantization scheme metadata and `NF4` normal-quantile codebook |
| `Schemas` | `Config` | Group-size power-of-two and scheme validation |
| `Engine` | `Codec`, `Gptq`, `Microscale` | Int8/Affine4/NF4/double-quant, GPTQ, FP8 `E4M3`/`E5M2`, `MXFP4`, `hadamardRotate` |
