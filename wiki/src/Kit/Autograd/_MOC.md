---
type: moc
path: "@root/src/Kit/Autograd"
tags: [moc, autograd]
---

# Autograd unit

The autograd unit is layered in six tiers, lowest first: Graph, Ops, Rules, Engine, Composite, Check. A module imports only from its own tier or a lower one. The tape is a value; operations answer the next tape beside the result, and backward rules are themselves recorded operations so gradients differentiate to any order.

## Graph

- [[Graph/Op]]: the closed set of differentiable operations and their name/arity table.
- [[Graph/Tape]]: variables, nodes, the recording switch, and pause/resume.

## Ops

- [[Ops/Arith]]: recorded pointwise arithmetic and activations.
- [[Ops/Structure]]: recorded matrix products, shape changes, reductions, and row gathers.
- [[Ops/Smooth]]: recorded square root, sine, cosine, error function, and softplus.
- [[Ops/Select]]: recorded selection, absolute value, maximum, minimum, clamping, and the constant comparison mask.
- [[Ops/Region]]: the element type of each operation inside a lowered region, and the recorded cast.

## Rules

- [[Rules/Backward]]: one gradient rule per operation in a const table.
- [[Rules/Pointwise]]: rule bodies for the pointwise operation kinds.

## Engine

- [[Engine/Backward]]: reverse accumulation, seeding, accumulation by identity, higher-order extension.

## Composite

- [[Composite/Functions]]: stabilized log-sum-exp, softmax, GELU, and SiLU built from recorded ops.
- [[Composite/Activations]]: leaky ReLU, ELU, hard tanh, and Mish built from recorded ops.

## Check

- [[Check/Gradcheck]]: analytic gradients compared against central differences.
