---
type: module
path: "@root/tools/Dag/Input/Manifest.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tool, dependency-gate, input, manifest]
aliases: [Dag.Input.Manifest, units manifest reader]
---

# Dag.Input.Manifest

> /** @Tools.Dag.Input.Manifest — reads units.toml into layers and unit specs and validates every entry */

## Purpose

Reads the architecture manifest `units.toml` into layers and unit specifications, and validates each unit entry against the rules the package applies to every unit. It is the only place where the manifest's text form is interpreted. Every other gate module sees a typed `Manifest`, never raw keys, and the validation findings it produces are reported under the invalid-manifest code.

## Interface

### Signatures

```pudu
export type Manifest = { layers: Array[Layer], units: Array[Spec] }

export const ROOT: Str = "Kit"

export fn parse(source: Str) -> Result[Manifest, Str]
export fn unitSchema(ranks: Set[Int]) -> Validator.Validator[Spec]
export fn validate(manifest: &Manifest) -> Array[Model.Finding]
```

`parse` is the only way a `Manifest` is produced. It fails with a message only when the document itself does not parse; an entry that parses but breaks a rule is a finding, not a parse error. The private readers `listAt`, `layerOf`, `specOf`, `text`, `whole`, `flag`, and `texts` map absent keys to empty values: a missing string is empty, a missing number is `-1` for layer and rank, and a missing flag is `false`.

### Governance

- Unit status is one of `active` or `planned`.
- Unit name is lowercase letters and digits joined by single hyphens, with no leading, trailing, or doubled hyphen.
- Module prefix is the package root `Kit` or a module beneath it.
- Layer is one of the ranks the manifest declares.
- Summary is non-empty.
- Unit names are unique; a repeated name is an invalid-manifest finding on the second entry.
- The validation of each entry runs through the package's own fluent validation rules (`Kit.Core.Validation.Rules`), so the gate and the package share one rule vocabulary.

### Linkage

- **Requires:** `Std.Toml.Read`, `Std.Toml` (standard library), [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`); `Kit.Core.Validation.Predicates` and `Kit.Core.Validation.Rules` (`@root/src/Kit/Core/Validation/Rules.pudu`); external root `PuduLangValidator` for the `Validator` type.
- **Consumed by:** [[tools/Dag]] (`@root/wiki/tools/Dag.md`), [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`), [[tools/Dag/Output/Report]] (`@root/wiki/tools/Dag/Output/Report.md`), [[tools/DagTest]] (`@root/wiki/tools/DagTest.md`).

## Algorithm

1. Parse the document text. On failure, return a parse error that names `units.toml`.
2. Read every `layer` table into a `Layer` with rank, name, and the `isolated` flag.
3. Read every `unit` table into a `Spec`. For each dependency category in declaration order, gather its array into `(category, target)` pairs, using the category's manifest key.
4. Read `external` and `tiers` as text arrays, and `platform` as the platform list.
5. In `validate`, collect the declared ranks as a set and build the unit schema from them.
6. For each unit, run the schema; each broken rule becomes one invalid-manifest finding naming the unit and the rule's message.
7. For each unit whose name was already seen, add one invalid-manifest finding for the duplicate.

## Negative Logic (Prohibited Paths)

- Do not let a missing or malformed field crash the reader; absent values take a documented default, and the schema is what decides validity.
- Do not merge `dev`, `test`, `build`, `platform-requires`, `backend`, `optional`, and `requires` into one list while reading; each keeps its category.
- Do not accept a module prefix outside the package root.
- Do not validate by hand-written checks where a schema rule exists; extend the schema instead.

## Edge Cases

- A unit with no `requires` key yields no structural dependencies; it is not an error.
- A `layer` value missing from the `layer` tables is an invalid-manifest finding, because the rank is not among the declared ranks.
- The unit name `Bad_Name` (underscore) fails the name rule; a name with an uppercase letter fails the same rule.
- A `summary` of empty text fails the summary rule and nothing else.
- The platform key read here is `platform`, while the manifest's category key is `platform-requires`; the two are distinct and the reader treats them as separate fields.

## Depth

Deep. The public surface is one parse function and one validation function. The private readers hide the typed-key extraction, the default-value policy, and the category expansion from every caller. Deletion test: removing the module pushes manifest key handling and rule checks into the analysis, where the graph logic would have to know the file format.

## Grill Log

- **Q:** Should a rule-breaking unit stop the whole parse?
  **A:** No. Parsing succeeds with the entry as written, and validation reports each broken rule as a separate finding. _Rationale:_ one manifest mistake should show every problem at once, so a developer fixes them in one pass. _Rejected:_ failing the parse on the first broken entry (reports one problem per run).
- **Q:** Why validate through the package's own rule vocabulary instead of local checks?
  **A:** The package already defines how names, ranks, and summaries are validated; reusing it keeps the gate and the package from disagreeing about what a valid unit name is. _Rationale:_ the two would otherwise drift. _Rejected:_ a private checker in the gate (a second definition of valid name).
- **Q:** Why does a missing `layer` default to `-1` rather than `0`?
  **A:** A missing rank must never be mistaken for the foundation layer; `-1` is undeclared, so the rank rule fails loudly. _Rationale:_ defaulting to a real layer would hide the omission. _Rejected:_ defaulting to `0` (would silently place a unit in the foundation).
- **Q:** Are the `platform` and `platform-requires` keys the same?
  **A:** No. The unit declares `platform` as its operating-system restriction (a unit property), while `platform-requires` is a dependency category. _Rationale:_ one describes where a unit builds, the other a dependency; they answer different questions. _Rejected:_ merging them under one key.

## Variants

- A typed schema for the whole document (all keys validated declaratively): deferred. The current per-field readers are short and the rules that matter are the ones on unit entries.
- Reporting duplicate names as a parse error: rejected; it is a semantic fault visible in the finding list alongside the other manifest faults.

## Referenced by

[[tools/Dag]] · [[tools/Dag/Checks/Analysis]] · [[tools/Dag/Output/Report]] · [[tools/DagTest]]
