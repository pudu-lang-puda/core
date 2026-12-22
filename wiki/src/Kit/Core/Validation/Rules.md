---
type: module
path: "@root/src/Kit/Core/Validation/Rules.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, validation, core]
aliases: [Rules, validators]
---

# Rules

> `@Kit.Core.Validation.Rules`: flat composition of fluent validator rules for manifests, configurations, and facts.

## Purpose

Gives every unit one way to build validators: `schema` collects coded rules into a validator, `check` builds one coded rule, `holds` and `failures` delegate execution to [[src/Kit/Core/Validation/Provider|Provider]] `run`, and `enforce` converts a refusal into an `KitError` of kind `InvalidArgument` at the unit boundary.

## Interface

### Signatures

```pudu
export fn schema[T](rules: Array[Rule.Rule[T]]) -> Validator.Validator[T]
export fn check[T, V](name: Str, select: Mapper[T, V], predicate: Mapper[V, Bool], code: Str, message: Str) -> Rule.Rule[T]
export fn holds[T](validator: &Validator.Validator[T], subject: T) -> Bool
export fn failures[T](validator: &Validator.Validator[T], subject: T) -> Array[Str]
export fn enforce[T](validator: &Validator.Validator[T], subject: T) -> Fallible[T]
export fn isTrue(fact: Bool) -> Bool
export fn isFalse(fact: Bool) -> Bool
```

### Governance

- Every validated record implements `HasValidator` and keeps its schema builder private. Each unit exports a thin `validateX` wrapper that delegates to Provider `validate`; explicit container and context-dependent schemas execute through Provider `run`.
- Refusal to the caller goes through `enforce` at the boundary. Inner code uses `holds`, `failures`, or the provider's full result.
- A rule carries a code and a message. `failures` renders each as `code: message`.
- Validators are built flat: one `schema` call lists its rules, with no nested combinators.
- Rules are built from the `PuduLangValidator` rule, result, and validator modules. This module adds no alternate rule model and does not call `Validator.validate` itself; Provider owns the sole runner call.

### Linkage

- **Requires:** [[Error]] (`@root/wiki/src/Kit/Core/Errors/Error.md`), [[Callback]] (`@root/wiki/src/Kit/Core/Functions/Callback.md`, the `Mapper` alias for `select` and `predicate`), [[Provider]] (`run`), and `PuduLangValidator` (the package's own rule, result, and validator modules).
- **Consumed by:** every validating unit (for example [[src/Kit/Cpu/Config/Options|Options]], [[src/Kit/Optim/Schedule/Rates|Rates]], [[src/Kit/Optim/Clipping/Gradients|Gradients]], [[src/Kit/Optim/Groups/Parameters|Parameters]], and [[src/Kit/Optim/Engine/Optimizers|Optimizers]]) and the fact-record test suites.

## Algorithm

1. `schema(rules)` creates an empty validator and adds each rule in order.
2. `check(name, select, predicate, code, message)`:
   1. Bind `select` to the name as the rule's reader.
   2. Attach `predicate` as the must-hold test.
   3. Attach the code.
   4. Attach the message.
   5. Build the finished rule.
3. `holds(validator, subject)` calls `Provider.run(validator, subject)` and returns its validity flag.
4. `failures(validator, subject)` calls `Provider.run(validator, subject)` and maps each failure to `errorCode: errorMessage`.
5. `enforce(validator, subject)`:
   1. Collect the failures through `failures`.
   2. If none, return `Ok(subject)`.
   3. Otherwise join the failures with `; ` and refuse with `InvalidArgument`.

## Negative Logic (Prohibited Paths)

- Do NOT throw or panic from a predicate. A predicate returns a boolean; a refusal is a failed rule.
- Do NOT call `enforce` below a unit boundary. Inner code uses `holds`, `failures`, or the full result.
- Do NOT call `Validator.validate` directly; [[src/Kit/Core/Validation/Provider|Provider]] is the sole runner.
- Do NOT drop failures to save a message. The full list is the contract.
- Do NOT nest combinators to group rules. Flat lists keep the validator readable.
- Do NOT use a `select` that reads outside the subject. Selectors are pure readers.

## Edge Cases

- An empty rule list yields a validator that accepts every subject; `enforce` returns `Ok`.
- A subject breaking several rules reports all of them, joined in rule order.
- `isTrue` and `isFalse` exist as named predicates so that rules over facts read as statements.

## Depth

DEPTH DEEP. Five functions cover construction, evaluation, and boundary conversion, and hide the rule plumbing of the validator package. Deletion test: removing the module makes every unit repeat the rule-to-error conversion, and the message formats would diverge.

## Grill Log

- **Q:** Should validators be built flat or nested?
  **A:** Flat. `schema` takes one array of coded rules. _Rationale:_ a flat list is read top to bottom and each rule's code is visible where it is declared. _Rejected:_ nested combinator families, which force readers to trace grouping to find a rule. **RESOLVED**
- **Q:** Why separate `holds` and `enforce`?
  **A:** `holds` answers a boolean for inner callers; `enforce` produces the error at the boundary. _Rationale:_ inner code should not construct error values it will discard. _Rejected:_ returning only a boolean, which loses the messages. **RESOLVED**
- **Q:** Which kind does a refused validation carry?
  **A:** `InvalidArgument`. _Rationale:_ a refused manifest or configuration is an argument from the caller's point of view. _Rejected:_ a per-unit kind, which would split one fault across several codes. **RESOLVED**
- **Q:** How are multiple failures joined?
  **A:** With `; ` in rule order. _Rationale:_ one message carries every broken rule, so a single retry can fix them all. _Rejected:_ reporting only the first failure. **RESOLVED**

## Variants

- Rejected: a validator that returns on the first failure. It is cheaper, but callers would fix one rule per attempt.
- Rejected: duplicating the external runner call in each unit. Provider owns the one execution path; Rules only builds rules and formats failures.

## Referenced by

- [[src/Kit/Core/Validation/Provider|Provider]]
- [[src/Kit/Cpu/Config/Options|Options]]
- [[src/Kit/Optim/Schedule/Rates|Rates]]
- [[src/Kit/Optim/Clipping/Gradients|Gradients]]
- [[src/Kit/Optim/Groups/Parameters|Parameters]]
- [[src/Kit/Optim/Engine/Optimizers|Optimizers]]
- [[architecture/QUALITY|Quality]]
- [[seams/Validation|Validation seam]]
- [[src/Kit/Distributed/Schemas/Group]]
