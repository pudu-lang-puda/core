# `Kit.Research`

**Layer 9 — Advanced ML Research** · `Requires: core, random, tensor, nn`

> Probabilistic inference, geometric and graph neural networks, self-supervised and continual learning paradigms, causal structural models, and neural operators.

## Formulation

The $E(n)$-equivariant graph layer updates invariant features $\mathbf{h}_i$ and equivariant coordinates $\mathbf{x}_i$ using only pairwise squared distances $\|\mathbf{x}_i - \mathbf{x}_j\|_2^2$:

$$
\mathbf{x}_i' = \mathbf{x}_i + \eta \sum_{j \in \mathcal{N}(i)} \phi\!\left(\|\mathbf{x}_i - \mathbf{x}_j\|_2^2\right)(\mathbf{x}_i - \mathbf{x}_j)
$$

guaranteeing $f(R\mathbf{x} + \mathbf{t}) = R f(\mathbf{x}) + \mathbf{t}$ for all orthogonal $R \in O(n)$ and translations $\mathbf{t} \in \mathbb{R}^n$.

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Probabilistic` | `Bayes`, `Distributions`, `Transforms`, `TransformApi`, `IdentityTransform` | Gaussian/Uniform/Bernoulli/Categorical/Exponential/Laplace/Beta/Gamma/Poisson log-prob, entropy, CDF, KL, sampling, bijective & identity transforms, and beta-VAE ELBO |
| `Graph` | `Gnn` | `Graph`, `gcnLayer`, `gatLayer`, $E(n)$-equivariant `egnnLayer` |
| `Learning` | `Paradigms` | InfoNCE, MAE, DQN Bellman, SAC soft-Q, MAML inner step, EWC penalty, Causal SCM `do(T)` ATE |
| `Operators` | `Fno` | 1D Fourier Neural Operator (`fno1dLayer`) truncated spectral convolution |
