---
type: module
path: "@root/src/Ai/Core/Validation/Rules.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, validation, core]
aliases: [Rules, validators]
---

# Rules

> `@Ai.Core.Validation.Rules`: flat composition of fluent validator rules for manifests, configurations, and facts.

## Purpose

Gives every unit one way to build validators: `schema` collects coded rules into a validator, `check` builds one coded rule, `holds` and `failures` answer the full result, and `enforce` converts a refusal into an `AiError` of kind `InvalidArgument` at the unit boundary.

## Interface

### Signatures

```pudu
export fn schema[T](rules: Array[Rule.Rule[T]]) -> Validator.Validator[T]
export fn check[T, V](name: Str, select: Mapper[T, V], predicate: Mapper[V, Bool], code: Str, message: Str) -> Rule.Rule[T]
export fn holds[T](validator: &Validator.Validator[T], subject: T) -> Bool
export fn failures[T](validator: &Validator.Validator[T], subject: T) -> Array[Str]
export fn enforce[T](validator: &Validator.Validator[T], subject: T) -> Result[T, AiError]
export fn isTrue(fact: Bool) -> Bool
export fn isFalse(fact: Bool) -> Bool
```

### Governance

- Every unit exports a `validateX` that returns the full validator result. Refusal to the caller goes through `enforce` at the boundary.
- A rule carries a code and a message. `failures` renders each as `code: message`.
- Validators are built flat: one `schema` call lists its rules, with no nested combinators.
- Rules are built from the `PuduLangValidator` rule, result, and validator modules. This module adds no alternate rule model.

### Linkage

- **Requires:** [[Error]] (`@root/wiki/src/Ai/Core/Errors/Error.md`), [[Callback]] (`@root/wiki/src/Ai/Core/Functions/Callback.md`, the `Mapper` alias for `select` and `predicate`), `PuduLangValidator` (the package's own validator modules).
- **Consumed by:** none inside the audited set. Units that validate manifests and configurations are outside this set.

## Algorithm

1. `schema(rules)` creates an empty validator and adds each rule in order.
2. `check(name, select, predicate, code, message)`:
   1. Bind `select` to the name as the rule's reader.
   2. Attach `predicate` as the must-hold test.
   3. Attach the code.
   4. Attach the message.
   5. Build the finished rule.
3. `failures(validator, subject)` runs the validator and maps each failure to `errorCode: errorMessage`.
4. `holds` returns the validity flag of the same run.
5. `enforce(validator, subject)`:
   1. Collect the failures.
   2. If none, return `Ok(subject)`.
   3. Otherwise join the failures with `; ` and refuse with `InvalidArgument`.

## Negative Logic (Prohibited Paths)

- Do NOT throw or panic from a predicate. A predicate returns a boolean; a refusal is a failed rule.
- Do NOT call `enforce` below a unit boundary. Inner code uses `holds` or the full result.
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

## Referenced by

None inside the audited set.
