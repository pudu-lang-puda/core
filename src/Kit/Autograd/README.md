# `Kit.Autograd`

**Layer 4 — Differentiation** · `Requires: core, tensor`

> Tape-recorded arbitrary-order reverse-mode and forward-mode automatic differentiation with numerical gradient verification.

## Formulation

For a differentiable composition $y = f(x)$, reverse-mode VJP propagates adjoints $\bar{v}_i = \sum_{j \in \text{out}(i)} \left(\frac{\partial v_j}{\partial v_i}\right)^\top \bar{v}_j$ in recorded operations (enabling higher-order derivatives), while forward-mode dual numbers $(x, \dot{x})$ propagate JVP tangents directly.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Graph` | `Op`, `Tape`, `NodeMeta` | Closed `Op` taxonomy, `Var`, `Node`, `Tape`, `detach`, `NodeMetadata`, `nextFunctions`, `inputGradBuffers`, `enforceGradLayoutPolicy` |
| `Ops` | `Arith`, `Structure` | Recorded arithmetic, `matmul`, `reshape`, `permute`, `concat`, `sliceAxis`, `gather` |
| `Rules` | `Backward` | Complete `const RULES` table of differentiable adjoint rules |
| `Engine` | `Backward`, `Forward`, `Control`, `HigherOrder`, `DualApi`, `ForwardAdApi`, `TensorHooks` | Reverse engine, dual JVP engine, `makeDual`/`unpackDual`/`DualLevelState`/`GradModeState`/`FunctionCtx`/`Variable`, post-accumulate gradient hooks, `noGrad`, hooks, rematerialization, custom VJP, `jacobian`, `hessian`, `hvp`, `vjp`, `gradcheck`, `gradgradcheck` |
| `Composite` | `Functions` | Higher-order differentiable `logSumExp`, `softmax`, `silu`, `gelu` |
| `Check` | `Gradcheck`, `GradcheckApi`, `Profiler` | Central finite-difference verification, `getNumericalJacobianWrtSpecificInput`, `onceDifferentiable`, event/memory profiler, and trace JSON export |
