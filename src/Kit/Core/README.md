# `Kit.Core`

**Layer 0 — Foundation** · `Requires: none`

> Shared algebraic types, IEEE-754 precision semantics, strided shape arithmetic, device descriptors, and generic schema validation.

## Formulation

Every boundary value $x \in \mathcal{D}$ is verified against a total predicate family $\Phi = \{\phi_i\}$ via `HasValidator`:

$$
\text{enforce}(x) =
\begin{cases}
\text{Ok}(x) & \text{if } \bigwedge_i \phi_i(x) \\
\text{Err}(\text{KitError}) & \text{otherwise}
\end{cases}
$$

## Tiers & Modules

| Tier | Module | Scope |
|---|---|---|
| `Functions` | `Callback`, `Combinators` | Shared higher-order function type aliases and combinators |
| `Constants` | `Limits`, `Version` | Package version and bounded domain constants |
| `Errors` | `Error` | Closed `KitError` taxonomy and diagnostic constructors |
| `Validation` | `Predicates`, `Rules`, `Provider` | Fluent rule schemas and generic `HasValidator` enforcement |
| `Types` | `DType`, `Shape` | Scalar dtype metadata, interchange codes, broadcasting, strides |
| `Platform` | `Device`, `Host`, `RuntimeConfig` | Compute device kinds, cross-platform OS/CPU/SIMD host probing, portable path/dylib conventions, immutable runtime settings |
| `Numeric` | `Precision` | Saturation bounds and `binary64` numeric utilities |
