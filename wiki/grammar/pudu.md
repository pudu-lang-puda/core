---
type: grammar
language: Pudu
version: "0.1.5"
tags: [grammar]
aliases: [Pudu Grammar, Pudu Laws]
---

# Grammar: Pudu 0.1.5

The laws below are observed in this repository. A change that breaks one fails `pudu check`, `pudu fmt --check`, `pudu lint`, or the test suites. Language semantics beyond these laws live in the language reference, not here.

## Modules and imports

- Every file starts with a module header and its `@since` attribute: `@since("0.1.0")` then `module Kit.Tensor.Storage.Tensor`.
- A module imports with `import Kit.Core.Errors.Error {KitError}` to bring named items into scope, or `import Kit.Core.Errors.Error as Error` to bring the module in under an alias.
- A module may be imported both ways in one file. `import M as Plural` may sit alongside `import M {Type}`, but the alias must differ from the imported name. Example from the entry module: `import Kit.Compute.Dispatch.Runtime {Runtime}` next to `import Kit.Compute.Dispatch.Runtime as Runtimes`.
- The keywords `where` and `module` are reserved. Do not use them as identifiers.
- Imports of the external validator package use its own root: `import PuduLangValidator.Rule as Rule`.
- Imports of the standard library use the `Std.` root, for example `Std.Math.Float as F`, `Std.Io as Io`, `Std.Result as Result`.

## Control flow

- Inside a match arm, a `return` or `break` is wrapped in braces: `case Err(e) => { return Err(e) }`.
- Fallible calls propagate with `?` inside functions that return `Result`. Do not hide an error with a default value unless the default is part of the contract.
- Absent values are read with `Std.Option.unwrapOr`. The `??` operator is not part of this grammar; do not write it.
- `Result` values are tested with `Std.Result.isErr` and `Std.Result.isOk`, not by inspecting their representation.

## Collections and records

- `Map` values are updated with `insert`. Maps are built with `mapOf([...])` for constant tables.
- Record fields need the `mut` qualifier to be assigned through. A record without `mut` is read only.
- Record update uses the spread form `Account{..*account, failures: account.failures + 1}`.
- Lambda parameters are named. `_` is not a valid lambda parameter name; name the parameter even when it is unused.

## Output

- Standard output is written with `Io.writeLine`. Test output goes through `Std.Test`.

## Attributes and documentation

- Every exported function, type, and constant carries `@since("0.1.0")`. Surface that is not yet stable is marked `@unstable`, and surface being retired is marked `@deprecated`.
- Every file opens with a header of the form `/** @Kit.<Unit>.<Folder>.<Entity> — intent */`. The entity segment names the file's principal type or the file's role.
- Public API functions and types carry JSDoc comments (`/** ... */` with `@param`, `@returns`, `@field`) or `///` doc comments for internal helpers. Comments describe the design or the invariant. They never narrate history and never carry issue numbers.
- Pure data records and closed enums use `derives Show, Ord, Encode, Decode` (from `Std.Show`, `Std.Order`, `Std.Json`) wherever all fields are derivable.

## Constants and kinds

- Every closed `Kind` sum type dispatches through a `const` factory table keyed by the enum: `const KINDS: Map[DeviceKind, KindInfo] = mapOf([...])`. Do not write an if-ladder or a match chain that re-derives the same facts per call.
- Lookup tables are `const` tables. Module-level `const` is the mechanism; a table that is rebuilt per call is a defect.
- Diagnostic codes and magic values live in a `Constants` tier as documented `export const` items, for example `Kit.Core.Constants.Limits.MAX_RANK`.

## Templates

- A `template` is a type-level function. It takes type parameters, each with an optional default (`E = KitError`), may use `extends`, `infer`, and `keyof`, and has no runtime cost.
- Use a template to name a repeated type shape instead of restating it. [[src/Kit/Core/Errors/Error|Error]] defines `Threaded`, `Attempt`, `AttemptOn`, and `AttemptWith`, with the package error as the default; [[src/Kit/Core/Functions/Callback|Callback]] holds the function shapes that the `Attempt` templates fill.

## Size and layout

- Source files stay below 500 lines. Split a file by responsibility before it becomes shallow.
- A file is placed in the folder of its unit and tier. The folder tiers are gated, see [[architecture/LAYERS]].

## Gates

Run in this order. CI runs the same sequence.

| Gate | Command |
| --- | --- |
| Check | `pudu check $(find src test tools -name '*.pudu')` |
| Format | `pudu fmt --check src test tools` |
| Lint | `pudu lint src test tools` |
| Dependency graph | `pudu run tools/Dag.pudu check` |
| Dependency graph suite | `pudu test tools/DagTest.pudu` |
| Tests | `pudu test test` |

The package pins the language with `language = ">=0.1.5 <0.2.0"` in `pudu.toml`. The compiler version used by CI is set in the workflow, not inferred locally.

## Prohibited patterns

- Explicit reliance on an unchecked `Option` without `unwrapOr` or a match.
- Re-deriving a table of facts inside a function instead of a `const` factory table.
- Hand-written diagnostic strings where a code constant exists.
- Unused declarations. Every function, constant, and type is used. See [[architecture/QUALITY]].
- Inline `fn(...)` types in signatures, fields, or tables. Use the `Kit.Core.Functions.Callback` aliases ([[src/Kit/Core/Functions/Callback|Callback]]).
- Deeply nested `match` chains; propagate errors with `?`, early returns, helper functions, and `const` factory tables.
- Inline validation schemas mixed into API/implementation files; place reusable validation schemas in dedicated `Schemas` modules respecting unit folder tiers.

## Referenced by

- [[00-INDEX]]
- [[architecture/LANGUAGE]]
- [[architecture/LAYERS]]
- [[architecture/QUALITY]]
- [[handoffs/2026-12-16-foundation|Foundation handoff]]
- [[src/Kit/Core/Functions/Callback|Callback]]
- [AGENTS](../../AGENTS.md)
- [CONTRIBUTING](../../CONTRIBUTING.md)
