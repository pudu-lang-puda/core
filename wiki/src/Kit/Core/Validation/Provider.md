---
type: module
path: "@root/src/Kit/Core/Validation/Provider.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, validation, core, provider]
aliases: [Provider, HasValidator]
---

# Provider

> `@Kit.Core.Validation.Provider`: the trait-keyed validation entry point and its type-level field companions.

## Purpose

Gives every validated type one place to declare its validator and every caller one generic function to run it. A type owns its rules in a private schema builder and exposes them through `impl HasValidator`. `validate` and `validateOk` are the only generic entry points; `run` executes an explicit validator when a schema depends on external context or the target is a built-in array type. The module also re-exports field-shaped error and result companions built with `Std.Types.Record` templates.

## Interface

### Signatures

```pudu
export template FieldErrors[T] { FormErrors[T] }
export template FieldResults[T, E = Str] { ResultFields[T, E] }
export trait HasValidator {
  fn validator(self: &Self) -> Validator.Validator[Self]
}
export fn validate[T: HasValidator](value: &T) -> Validation.ValidationResult
export fn validateOk[T: HasValidator](value: &T) -> Result[T, Validation.ValidationResult]
export fn isValid[T: HasValidator](value: &T) -> Bool
export fn failures[T: HasValidator](value: &T) -> Array[Str]
export fn enforce[T: HasValidator](value: &T) -> Result[T, KitError]
export fn validateAll[T: HasValidator](values: &Array[T]) -> Array[Validation.ValidationResult]
export fn enforceAll[T: HasValidator](values: &Array[T]) -> Result[Array[T], KitError]
export fn run[T](validator: &Validator.Validator[T], value: T) -> Validation.ValidationResult
```

### Governance

- Every validated nominal record implements `HasValidator` in the module that declares the type, returning its private schema builder. Pudu's orphan rule requires an implementation beside the trait or the nominal target type, so the domain module owns it.
- `validate` is the one generic runtime path: it reads the validator from the trait and answers every failure. `validateOk` returns `Ok(value)` when valid and `Err(result)` otherwise; it never supplies a replacement value.
- `run` executes an already-built validator for schemas that carry external context (manifest ranks) or for built-in containers that cannot own a trait implementation (`Array[Group]`). Domain records use `validate`; `Rules.holds` and `Rules.failures` use `run`.
- `Validator.validate` is called only in this module. Units construct rules through [[src/Kit/Core/Validation/Rules|Rules]] and execute them through `validate`, `validateOk`, or `run`.
- `FieldErrors[T]` maps each field of record `T` to `Option[Str]`; `FieldResults[T, E]` maps each field to `Result[T[K], E]` with default error `Str`. Both come from `Std.Types.Record` and hold no rules.

### Linkage

- **Requires:** `Std.Types.Record` (`FormErrors`, `ResultFields`), `PuduLangValidator.Result` (`ValidationResult`), `PuduLangValidator.Validator` (`Validator`).
- **Consumed by:** [[src/Kit/Core/Validation/Rules|Rules]] (`run`), [[src/Kit/Cpu/Config/Options|Options]], [[src/Kit/Optim/Schedule/Rates|Rates]], [[src/Kit/Optim/Clipping/Gradients|Gradients]], [[src/Kit/Optim/Groups/Parameters|Parameters]], [[src/Kit/Optim/Engine/Optimizers|Optimizers]], and type-level API boundaries.

## Algorithm

1. `validate(value)` calls `value.validator()` to obtain a `Validator[Self]`, then runs it over the dereferenced value through `Validator.validate` and returns the full `ValidationResult`.
2. `validateOk(value)` calls `validate(value)`. When `isValid` is true it returns `Ok(*value)`; otherwise it returns `Err(result)`.
3. `run(validator, value)` calls `Validator.validate(validator, value)` and returns the full result. It is the explicit-validator path used by `Rules` helpers and context-dependent schemas.
4. `FieldErrors[T]` and `FieldResults[T, E]` expand at compile time through `FormErrors` and `ResultFields`; they emit no runtime code and contain no validation logic.

## Negative Logic (Prohibited Paths)

- Do NOT call `Validator.validate` outside this module; use `validate`, `validateOk`, or `run`.
- Do NOT write a per-type `validateXxx` that rebuilds a validator and calls the external runner. Keep the rule builder private and implement `HasValidator`; exported wrappers only delegate to `validate`.
- Do NOT place rules in a template or derive. Templates shape companion types only; rules stay in the domain schema builder.
- Do NOT supply a default for an invalid value. `validateOk` returns `Err`, and boundary enforcement returns an `KitError`.
- Do NOT create a second validator provider for a special type. Implement the trait beside the type, or use `run` only for context-dependent or built-in-container schemas.

## Edge Cases

- A validator with no rules accepts every value; `validateOk` returns the value unchanged.
- A failing result with several failures is returned whole by `validate` and passed whole to `Err` by `validateOk`.
- Pudu rejects `impl HasValidator for Array[Group]` because neither the trait nor the nominal type `Array[Group]` is declared in the implementing module; the group-list schema stays an explicit validator executed through `validateGroups` and `run`.
- A type declared in a test module may implement `HasValidator` beside its declaration, which lets tests exercise the same generic path.
- `FieldErrors[T]` and `FieldResults[T, E]` are compile-time aliases; assigning ordinary record values of the expanded shape requires no conversion.

## Depth

DEPTH DEEP. One generic runner, one result conversion, two type-level companions, and the trait seam isolate every domain from the external validator package. Deletion test: every unit would rebuild `Validator.validate` and invent its own trait-dispatch path.

## Grill Log

- **Q:** Why a `HasValidator` trait and generic `validate[T]` instead of per-type `validateXxx` functions that all call the external validator?
  **A:** The rules remain private to the type's module, while execution has one generic path and one place that calls `Validator.validate`. _Rationale:_ new types add an impl and a builder, not another runner; call sites use `validate(&value)`. _Rejected:_ repeating `let validator = ...; Validator.validate(&validator, *value)` in every domain module. **RESOLVED**
- **Q:** Why keep `run` beside `validate`?
  **A:** Some schemas are not owned by a single type: manifest validation depends on ranks read from the document, and `Array[Group]` cannot own a trait impl under Pudu's orphan rule. `run` executes those explicit validators, and `Rules.holds` and `Rules.failures` delegate to it so the external call still lives in one module. _Rationale:_ the trait path stays for nominal records while context-dependent and container schemas stay fluent. _Rejected:_ a nominal wrapper record for group lists, which would change the public API, or a second call to `Validator.validate` in `Rules`. **RESOLVED**
- **Q:** Why templates for `FieldErrors` and `FieldResults`?
  **A:** They derive per-field companion shapes from `T` through `Std.Types.Record` without repeating field lists, and they compile away. _Rationale:_ type-level presentation layers stay in sync with `T` while rules remain runtime schemas. _Rejected:_ hand-written error records copied per type. **RESOLVED**
- **Q:** Why not use `derive`?
  **A:** Pudu derives synthesize trait implementations from field and variant shapes for generic traits such as `Eq`, `Show`, and `Json.Encode`. Validation rules and their codes are specific to each type, so each type implements `HasValidator` and supplies its own schema builder. _Rationale:_ derive cannot infer semantic predicates from a field shape. _Rejected:_ a fake generic derive that would need rules encoded in attributes and still duplicate the schema layer. **RESOLVED**

## Variants

- Rejected: storing validators in a global map keyed by type name. Type names are not runtime values and a map lookup would lose compile-time checking.
- Rejected: a builder object per type with mutable rule lists. Validators are immutable values built from flat rule arrays.

## Referenced by

[[src/Kit/Core/_MOC|Core MOC]] · [[src/Kit/Core/Validation/Rules|Rules]] · [[seams/Validation|Validation seam]] · [[architecture/QUALITY|Quality]] · [[decisions/ADR-0006-hasvalidator-provider|ADR-0006]] · [[src/Kit/Cpu/Config/Options|Options]] · [[src/Kit/Optim/Schedule/Rates|Rates]] · [[src/Kit/Optim/Clipping/Gradients|Gradients]] · [[src/Kit/Optim/Groups/Parameters|Parameters]] · [[src/Kit/Optim/Engine/Optimizers|Optimizers]]
