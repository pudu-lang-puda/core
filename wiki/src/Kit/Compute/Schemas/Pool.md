---
type: module
path: "@root/src/Kit/Compute/Schemas/Pool.pudu"
fidelity: Active
subsystem: "[[Execution abstractions]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, compute, schemas, validation]
aliases: [PoolSchemas]
---

# Pool (Schemas)

> `@Kit.Compute.Schemas.Pool`: dedicated validation schemas for `PoolConfig`.

## Purpose

Keeps `PoolConfig` validation rules isolated in the `Schemas` tier rather than inside `Kit.Compute.Memory.Pool`.

## Interface

### Signatures

```pudu
export fn poolConfigSchema() -> Validator.Validator[PoolConfig]
export fn validatePoolConfig(config: &PoolConfig) -> Validation.ValidationResult
export fn enforcePoolConfig(config: PoolConfig) -> Result[PoolConfig, KitError]
```

## Grill Log

- **Q:** Why separate `Schemas` from `Memory`?
  **A:** Keeps domain execution modules focused on algorithms while schemas live in their own tier. _Rationale:_ cleaner separation of concerns and acyclic tier layering. _Rejected:_ mixing schemas inside `Pool.pudu`. **RESOLVED**

## Referenced by

[[src/Kit/Compute/_MOC]] · [[test/Kit/ComputeTest]]
