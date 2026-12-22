---
type: module
path: "@root/src/Kit/Optim/Engine/Optimizers.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, optim, engine, optimizers]
aliases: [Optimizers, Kit.Optim.Engine.Optimizers]
---

# Optimizers

> `@Kit.Optim.Engine.Optimizers`: the closed optimizer set, its metadata and update-rule tables, state slots, and the functional step.

## Purpose

Owns every optimizer algorithm as a closed `Algorithm` enum with two const tables keyed by it: a metadata table and a table of prebuilt update rules. Optimizer state is a value holding the global step and per-parameter first/second slots. `Config` implements `HasValidator` over a private two-rule configuration schema; `apply` validates the configuration, assigns hyperparameters to trainable parameters through `Groups`, runs the algorithm's update rule for each trainable parameter, and returns updated parameters and state.

## Interface

### Signatures

```pudu
export type Algorithm =
  | Sgd | Momentum | Adagrad | RmsProp | Adam | AdamW | Adamax | RAdam | Lion | Lamb
export type Info = { name: Str, decoupled: Bool }
export type Slot = { first: Tensor, second: Tensor }
export type State = { step: Int, slots: Map[Str, Slot] }
export type Config = { algorithm: Algorithm, hyper: Hyper, groups: Array[Group] }
export type Request = { hyper: Hyper, param: Tensor, grad: Tensor, first: Tensor, second: Tensor, step: Int }
export type Outcome = { param: Tensor, first: Tensor, second: Tensor }
export type Update = Mapper[Request, Fallible[Outcome]]

export const ALGORITHMS: Array[Algorithm]
export fn info(algorithm: Algorithm) -> Info
export fn emptyState() -> State
export fn validateConfig(config: &Config) -> Validation.ValidationResult
export fn create(algorithm: Algorithm, hyper: Hyper, groups: &Array[Group]) -> Fallible[Config]
export fn withRate(config: &Config, rate: Float64) -> Fallible[Config]
export fn apply(config: &Config, params: &Store, grads: &Store, state: &State) -> Stored[State]
```

### Governance

- `ALGORITHMS` lists every kind in declaration order; `INFOS` and `RULES` are const tables keyed by `Algorithm`; unknown kinds answer a fallback `Info` or `UnsupportedOperation`.
- `Info.decoupled` reports whether weight decay is applied outside the gradient: true for AdamW, RAdam, Lion, LAMB; false for SGD, Momentum, Adagrad, RMSProp, Adam, Adamax.
- `configValidator` is private and builds a flat schema with two checks: `hyper` (`OPT0300`) accepts when `Parameters.validateHyper(&hyper).isValid`; `groups` (`OPT0310`) accepts when `Parameters.validateGroups(&groups).isValid`. `impl HasValidator for Config` returns it, `validateConfig` delegates to Provider `validate`, and `create` and `apply` enforce the configuration with `Rules.enforce` to `InvalidArgument`.
- `apply` skips frozen parameters (leaving them unchanged), requires a gradient of the same shape for every trainable parameter (`InvalidArgument` for missing, `ShapeMismatch` for wrong shape), initializes missing slots as zero tensors shaped like the parameter, uses `step = state.step + 1`, and replaces tensors through `Store.replace` preserving order and frozen flags.
- `withRate(config, rate)` sets the base learning rate to `rate` and multiplies every group's learning rate by `rate / base`, so each group keeps its ratio to the base. It refuses a rate that is not finite and non-negative (`OPT0301`), and refuses groups when the base rate is zero because no ratio exists.
- Update formulas per element (`g` gradient, `w` parameter, `m` first slot, `v` second slot, `t` step, `b1`, `b2`, `lr`, `wd`, `eps`):
  - **Sgd** (decay coupled): `g' = g + wd w`; `w' = w - lr g'`.
  - **Momentum**: `g' = g + wd w`; `m' = momentum m + g'`; `w' = w - lr m'`.
  - **Adagrad**: `g' = g + wd w`; `v' = v + g'^2`; `w' = w - lr g' / (sqrt(v') + eps)`.
  - **RmsProp**: `g' = g + wd w`; `v' = b2 v + (1 - b2) g'^2`; `w' = w - lr g' / (sqrt(v') + eps)`.
  - **Adam**: `g' = g + wd w`; `m' = b1 m + (1 - b1) g'`; `v' = b2 v + (1 - b2) g'^2`; `mh = m'/(1-b1^t)`; `vh = v'/(1-b2^t)`; `w' = w - lr mh/(sqrt(vh) + eps)`.
  - **AdamW**: `m' = b1 m + (1-b1) g`; `v' = b2 v + (1-b2) g^2`; `mh = m'/(1-b1^t)`; `vh = v'/(1-b2^t)`; `w' = w - lr (mh/(sqrt(vh)+eps) + wd w)`.
  - **Adamax**: `g' = g + wd w`; `m' = b1 m + (1-b1) g'`; `v' = max(b2 v, |g'|)`; `w' = w - lr (m'/(1-b1^t)) / (v' + eps)`.
  - **RAdam** (decoupled decay): `m'`, `v'` as Adam on raw `g`; `rho_inf = 2/(1-b2) - 1`; `rho_t = rho_inf - 2 t b2^t/(1-b2^t)`; if `rho_t > 4`, `r = sqrt((rho_t-4)(rho_t-2)rho_inf / ((rho_inf-4)(rho_inf-2)rho_t))` and `u = r mh/(sqrt(vh)+eps)`, else `u = mh`; `w' = w - lr (u + wd w)`.
  - **Lion** (decoupled decay): `c = b1 m + (1-b1) g`; `w' = w - lr (sign(c) + wd w)`; `m' = b2 m + (1-b2) g`; `v` unchanged.
  - **LAMB** (decoupled decay): moments as Adam on raw `g`; `u = mh/(sqrt(vh)+eps) + wd w`; trust ratio `r = ||w|| / ||u||` when both norms are positive, else 1; `w' = w - lr r u`.

### Linkage

- **Requires:** [[Store]], [[Parameters]], [[Tensor]], [[Rules]] (`schema`, `check`, `enforce`), [[src/Kit/Core/Validation/Provider|Provider]] (`HasValidator`, `validate`), [[Callback]] (`Mapper`), [[Error]], `Std.Math.Float`, validation result and validator.
- **Consumed by:** training loops, tests.

## Algorithm

1. `configValidator` builds the two-rule configuration schema, delegating hyperparameter and group checking to `Parameters.validateHyper` and `Parameters.validateGroups`. `impl HasValidator for Config` returns it; `create` builds a `Config` and calls `Rules.enforce` over `configValidator`.
2. `validateConfig` calls Provider `validate(config)` for inspection. `apply` calls `Rules.enforce` over `configValidator`, assigns hyperparameters to trainable parameter names via `Parameters.assign`, and reads the next step.
3. For each trainable name, reads the parameter and its gradient, validates shape agreement, creates or fetches its slot (zero tensors on first use), and calls `RULES.get(config.algorithm)` with a `Request`.
4. On success, stores the updated parameter through `Store.replace` and records the updated slot; frozen parameters are left untouched.
5. Returns the new parameter store and a new `State` with the advanced step and slot map.

## Negative Logic (Prohibited Paths)

- Do NOT branch on the algorithm enum outside the table; every algorithm is one table entry.
- Do NOT mutate tensors, state, or stores in place.
- Do NOT apply updates to frozen parameters or consume gradients of buffers.
- Do NOT silently skip a missing gradient or accept a shape mismatch.
- Do NOT recompute bias-correction powers from stale steps; use the next step consistently.
- Do NOT call `Validator.validate` directly; `validateConfig` delegates to Provider `validate` and configuration checks go through `Rules.enforce`.

## Edge Cases

- The first `apply` call uses step one; bias corrections are positive because beta parameters are strictly below one.
- A parameter store with no trainable entries answers the same store and a state whose step advances by one with slots unchanged.
- Zero gradients still move parameters under weight decay and moments as the formulas state.
- LAMB trust ratio falls back to one when either tensor norm is zero.
- Repeated calls accumulate moments in the returned state; reusing an older state replays the same step deterministically.

## Depth

DEPTH DEEP. Ten update formulas, slot lifecycle, validation, group assignment, and store/state updates live here. Deletion test: every training loop would re-implement moment bookkeeping and bias correction.

## Grill Log

- **Q:** Why two slots per parameter for every algorithm? **A:** One slot layout keeps state construction, serialization, and tests uniform. _Rationale:_ unused slots cost only zero tensors in this unit and are clearly documented per algorithm. _Rejected:_ an algorithm-dependent state union, which would push dispatch into state access. **RESOLVED**
- **Q:** Why are update rules table entries over a request record? **A:** The table needs one callback shape for all algorithms; a request record carries tensors, step, and hyperparameters without inline function types. _Rationale:_ `Mapper[Request, ...]` reuses the shared callback alias. _Rejected:_ algorithm-specific function signatures. **RESOLVED**
- **Q:** Why compute the step inside `apply` from state? **A:** Callers should not be able to desynchronize moments and bias correction. _Rationale:_ one step counter owned by state. _Rejected:_ a separate step argument callers must increment. **RESOLVED**
- **Q:** Why scale every group by the same factor instead of setting each group to the new rate? **A:** A group's rate is a configured multiple of the base, so one shared factor keeps those ratios through a schedule. _Rationale:_ the whole configuration moves together. _Rejected:_ overwriting group rates with the base rate, which erases per-group ratios. **RESOLVED**

## Variants

- Rejected: an optimizer object with mutable fields; functional steps work with value stores and are easy to test against hand formulas.

## Referenced by

[[Rates]] · [[Gradients]] · [[Parameters]] · [[src/Kit/Core/Validation/Provider|Provider]] · [[Kit.OptimTest]] · [[test/Kit/ModuleHooksTest]]
