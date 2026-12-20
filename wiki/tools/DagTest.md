---
type: module
path: "@root/tools/DagTest.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, tool, dependency-gate, test]
aliases: [DagTest, gate suite]
---

# DagTest

> /** @Tools.DagTest.Suite — the gate finds cycles with their paths, refuses upward and cross-backend edges, undeclared and private imports, and orders units dependencies first */

## Purpose

The test suite of the dependency gate. It states the gate's contract as fixtures: a small three-layer manifest with one isolated middle layer, a clean source set, and one broken variant per finding kind. Each fixture asserts the codes it produces, so a change to the judgement shows up as a named failing check rather than a changed diagnostic.

## Interface

### Signatures

```pudu
fn main() -> Int
```

`main` is the only entry. It builds four checks, runs them, writes each failure to standard error, and returns the test report's status. The private types `AlgorithmFacts`, `GateFacts`, and `TierFacts` hold the outcomes of each fixture group; the private fixture builders `layers`, `unit`, `source`, `codes`, `cleanManifest`, and `cleanSources` build the inputs.

### Governance

- Each fixture asserts a complete property: the exact codes for a clean graph, an exact cycle message, the exact order of an acyclic graph, exact tier codes. Loose assertions are used only where the rule is "contains a code".
- A fixture belongs to one finding kind or one algorithm fact. Fixtures do not share mutable state.
- Fixtures use the real analysis and the real manifest parser; no stubs replace the judgement under test.
- A failing check is reported by name; the suite does not swallow failures.

### Linkage

- **Requires:** `Std.Io`, `Std.Test` (standard library); `Kit.Core.Validation.Rules` (`@root/src/Kit/Core/Validation/Rules.pudu`) for the assertion schemas; [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`), [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`), [[tools/Dag/Graph/Algorithms]] (`@root/wiki/tools/Dag/Graph/Algorithms.md`), [[tools/Dag/Input/Manifest]] (`@root/wiki/tools/Dag/Input/Manifest.md`); external `PuduLangValidator`.
- **Consumed by:** none. The suite is run as its own program.

## Algorithm

1. `algorithmFacts`: run the component search, the order, the blocked set, the acyclic order, the cycle path, and the reverse reachability over fixed adjacency lists.
2. `gateFacts`: build the clean manifest and its sources, the cyclic, upward, across-backend, planned, bad-name, self-loop, and undeclared variants, and record the codes each produces. Also record the impact of changing the middle unit in the clean graph.
3. `tierFacts`: build a unit with two tiers and record the codes for downward, upward, facade, and unlisted imports, and the parsed tier order.
4. `main` runs four checks: the algorithm facts against their schema, the gate facts against their schema, the tier facts against their schema, and one equality check that a manifest keeps dependency categories apart (one test-category entry yields one dependency).
5. Each failing check is written to standard error; the run status is returned.

## Negative Logic (Prohibited Paths)

- Do not weaken an exact assertion to a contains-check to make a fixture pass; inspect the semantic change first.
- Do not add a fixture that depends on the order of unrelated fixtures.
- Do not replace the analysis with a stub inside the suite.
- Do not assert a finding count that hides which code fired.

## Edge Cases

- Coverage: the suite asserts DAG001 through DAG007, DAG009, DAG011, DAG012, and DAG013 by fixture; DAG008 (undeclared external package root) and DAG010 (unused declaration) are not asserted by any fixture.
- The cycle path test asserts the exact message text, so any change to its wording is a visible failure.
- The manifest fixture uses a planned unit, a bad name, an unknown layer, and an empty summary, and asserts four DAG011 findings: one per broken rule.
- No fixture covers the output renderer, the scanner, or the query commands' unknown-name behavior. These are gaps: the renderer and the scanner need diagnostic and output fixtures before the gate's diagnostics can be claimed stable.

## Depth

Shallow as a module, but it carries the specification of the gate. Its depth is its coverage, not its code. Deletion test: removing the suite would remove the only executable statement of the gate's rules.

## Grill Log

- **Q:** Should each finding kind have its own named test?
  **A:** The gate suite groups finding kinds into one check with one assertion per kind, so a failure names the kind that broke. _Rationale:_ one test per kind would multiply the fixture builders without adding information. _Rejected:_ one test function per kind (more boilerplate for the same named failure).
- **Q:** Should the suite test the query commands?
  **A:** The impact answer is covered for one change; requirements and the unknown-name case are not. _Rationale:_ impact is the query with the richest result; the unknown-name defect is recorded in the analysis decision and must be covered when fixed. _Rejected:_ leaving the query path untested indefinitely.
- **Q:** Must the suite run at the optimisation level the release uses?
  **A:** The suite runs at whatever level the package test runner selects; numeric fixtures are not involved, so no level-specific expectation is recorded. _Rationale:_ the gate's facts are integer and string facts. _Rejected:_ a separate level-specific run.
- **Q:** Should the manifest category check be part of the gate suite or the manifest suite?
  **A:** It stays here because it guards the category decision the gate depends on. _Rationale:_ a regression that merges categories would change cycles and order, which this suite judges. _Rejected:_ a separate manifest suite (splits the contract across files).

## Variants

- Property-based generation of random graphs: deferred; the fixtures state exact expected facts, which is what the gate's contract needs.
- A golden file of the full diagnostic output: rejected for now; a golden file would require updating on every wording change without a semantic review step.

## Referenced by

No module imports this suite. See [[tools/_MOC]].
