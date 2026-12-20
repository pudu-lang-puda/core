---
type: module
path: "@root/src/Kit/Metal/Schemas/Options.pudu"
fidelity: Active
subsystem: "[[Hardware backends]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, metal, schemas, validation]
aliases: [MetalOptionSchemas]
---

# Options (Schemas)

> `@Kit.Metal.Schemas.Options`: dedicated validation schemas for `MetalOptions`.

## Purpose

Keeps `MetalOptions` validation rules isolated in the `Schemas` tier for `Kit.Metal.Backend.Metal` and callers.

## Interface

### Signatures

```pudu
export fn optionsSchema() -> Validator.Validator[MetalOptions]
export fn validateOptions(options: &MetalOptions) -> Validation.ValidationResult
export fn checked(options: MetalOptions) -> Result[MetalOptions, KitError]
```

## Grill Log

- **Q:** Why place `Schemas` between `Config` and `Backend`?
  **A:** `Config` declares the data record, `Schemas` validates it, and `Backend` enforces it at construction with zero cycles. _Rationale:_ strict tier order. _Rejected:_ inline schema in `Options.pudu`. **RESOLVED**

## Referenced by

[[src/Kit/Metal/_MOC]] · [[src/Kit/Metal/Backend/Metal]] · [[test/Kit/ComputeTest]]
