---
type: module
path: "@root/src/Kit/Research/Graph/Gnn.pudu"
fidelity: Active
subsystem: "[[Research]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, research, graph, gnn, gcn, gat, egnn, equivariant]
---

# Gnn (Research)

> `@Kit.Research.Graph.Gnn`: Graph representation, Graph Convolutional Network (`gcnLayer`), Graph Attention Network (`gatLayer`), and E(n)-Equivariant Graph Neural Network (`egnnLayer`).

## Grill Log
- **Q:** How does `egnnLayer` guarantee E(n) equivariance to 3D rotations and translations?
  **A:** Messages depend only on pairwise squared Euclidean distances `||x_i - x_j||^2` (which are E(n)-invariant), and coordinate updates are linear combinations of relative displacement vectors `(x_i - x_j)` weighted by invariant scalars, guaranteeing `f(R x + t) = R f(x) + t`. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]]
