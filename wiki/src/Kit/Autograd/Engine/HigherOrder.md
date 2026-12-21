---
type: module
unit: autograd
tier: Engine
source: src/Kit/Autograd/Engine/HigherOrder.pudu
---

# `Kit.Autograd.Engine.HigherOrder`

Higher-order differentiation operators: `jacobian`, `hessian`, `hvp`, `vhp`, `vjp`, and second-order `gradgradcheck`.

## Exports

- `VectorFn`, `ScalarFn`
- `jacobian`, `hessian`, `hvp`, `vhp`, `vjp`, `gradgradcheck`

## Grill Log

- **Q**: Why use symmetric central differences for `hessian`?
  **A**: Achieves $O(\varepsilon^2)$ accuracy while preserving exact matrix symmetry $H_{ij} = H_{ji}$.

## Referenced by

- [[src/Kit/Autograd/README]]
