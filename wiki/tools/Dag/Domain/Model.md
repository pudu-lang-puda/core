---
type: module
path: "@root/tools/Dag/Domain/Model.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tool, dependency-gate, domain]
aliases: [Dag.Domain.Model, gate vocabulary]
---

# Dag.Domain.Model

> /** @Tools.Dag.Domain.Model — the vocabulary of the dependency gate: units, edge categories, sources, and findings */

## Purpose

The shared vocabulary of the gate. It defines what a dependency category is, what a layer and a unit specification are, what an observed source looks like, and the closed set of finding kinds with their codes, severities, and remedies. Every other gate module speaks in these types, so the codes and remedies a user reads come from exactly one table.

## Interface

### Signatures

```pudu
export type Category =
  | Requires
  | Optional
  | Development
  | Testing
  | Building
  | Platform
  | Backend

export type CategoryInfo = { key: Str, structural: Bool }
export const ALL_CATEGORIES: Array[Category]
export fn categoryInfo(category: Category) -> CategoryInfo

export type Layer = { rank: Int, name: Str, isolated: Bool }

export type Spec = { name: Str, prefix: Str, layer: Int, status: Str, summary: Str, deps: Array[(Category, Str)], external: Array[Str], platforms: Array[Str], tiers: Array[Str] }

export type Edge = { from: Str, to: Str, category: Category, origin: Str }

export type Source = { path: Str, declared: Str, imports: Array[(Str, Int)] }

export type Severity =
  | Fatal
  | Advisory

export type FindingKind =
  | Cycle
  | SelfLoop
  | UnknownUnit
  | Undeclared
  | LayerViolation
  | PrivateAccess
  | PlannedHasSource
  | UndeclaredExternal
  | UnownedModule
  | UnusedDeclaration
  | InvalidManifest
  | TierViolation
  | UnknownTier

export type FindingInfo = { code: Str, severity: Severity, remedy: Str }
export fn findingInfo(kind: FindingKind) -> FindingInfo

export type Finding = { kind: FindingKind, message: Str, units: Array[Str], origins: Array[Str] }
export fn finding(kind: FindingKind, message: Str, units: Array[Str], origins: Array[Str]) -> Finding
export fn isFatal(found: &Finding) -> Bool
```

### Governance

- Every `FindingKind` has exactly one row in the private finding table, carrying its code, severity, and remedy. Adding a kind without a row falls through to the unknown code `DAG000`, which is a defect.
- Every `Category` has one row in the private category table. Only `structural` categories take part in cycles, layering, and build order.
- Codes are stable identifiers. A code is never reused for a different meaning.
- Severity is decided here and nowhere else; `isFatal` is the only test of whether a finding fails the gate.

### Linkage

- **Requires:** none inside the gate. Consumes the standard text and collection types only.
- **Consumed by:** [[tools/Dag]] (`@root/wiki/tools/Dag.md`), [[tools/Dag/Input/Manifest]] (`@root/wiki/tools/Dag/Input/Manifest.md`), [[tools/Dag/Input/Scan]] (`@root/wiki/tools/Dag/Input/Scan.md`), [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`), [[tools/Dag/Checks/Tiers]] (`@root/wiki/tools/Dag/Checks/Tiers.md`), [[tools/Dag/Output/Report]] (`@root/wiki/tools/Dag/Output/Report.md`), [[tools/DagTest]] (`@root/wiki/tools/DagTest.md`).

## Algorithm

1. A finding is built by [[tools/Dag/Domain/Model]] `finding` from a kind, a message, the unit names involved, and the origins (manifest key or source line) that justify it.
2. Its code, severity, and remedy are read from the finding table at render time, not stored on the finding.
3. `isFatal` looks up the severity of the finding's kind. The analysis gate passes only when no fatal finding remains.
4. A category's manifest key comes from the category table; the manifest reader and the graph writer both read keys from here, so the names cannot drift.

## Negative Logic (Prohibited Paths)

- Do not store a code or severity on a finding instance; the table is the only source.
- Do not merge categories. `Development` and `Testing` are not structural and must never be folded into `Requires`.
- Do not add a finding kind without a code, a severity, and a remedy that names the fix in the user's terms.
- Do not reuse `DAG000`.

## Edge Cases

- A category or kind missing from its table answers a placeholder (`?` or `DAG000`). The tables are complete, so these answers are unreachable; they exist only to keep the lookup total.
- `DAG010` is advisory and does not fail the gate. The other twelve codes are fatal.
- One kind covers two situations: `UnknownUnit` (`DAG003`) is raised both for a declared target that is not a unit and for an import whose module belongs to no unit. The message text tells them apart; the code does not.

## Depth

Deep relative to its size. The interface is seven types and four functions, and it hides the complete mapping from problem kinds to codes, severities, and remedies. Deletion test: without this module the codes, severities, and remedies would be restated at every report site and would drift apart.

## Grill Log

- **Q:** Should a finding carry its own code and severity?
  **A:** No. The code, severity, and remedy come from one table keyed by kind. _Rationale:_ a single source makes the codes stable and lets the remedy text be reviewed in one place. _Rejected:_ storing the strings on each finding (copies drift; an unknown kind could carry a code that another kind uses).
- **Q:** Why are dependency categories never merged?
  **A:** Each category keeps its own manifest key and its own structural flag. Dev and test edges are recorded and listed but do not shape cycles, layering, or build order. _Rationale:_ a test dependency that loops back must not make the production build order impossible; merging would lose the distinction a reviewer needs. _Rejected:_ one generic dependency list with a tag (every consumer would have to re-filter the tag, and a missed filter would reintroduce the false cycle).
- **Q:** Why are the finding codes a closed list of thirteen?
  **A:** The closed set lets the gate refuse an unknown code in tests and keeps the remedy table reviewable. _Rationale:_ an open set would let an analysis add a kind that no document explains. _Rejected:_ free-form string codes produced by each check.
- **Q:** Is a planned unit's dependency counted when the unit has no source?
  **A:** Yes. Its declared structural edges still shape layering and order, so the placeholder reserves the graph position before source exists. _Rationale:_ this is the stated purpose of the `planned` status. _Rejected:_ ignoring planned units until they have source (would let a planned unit be placed on the wrong layer unnoticed).

## Variants

- Codes derived from the kind name at runtime: rejected; a rename would silently change a published code.
- A separate module per category: rejected; the category set is closed and seven entries.

## Referenced by

[[tools/Dag]] · [[tools/Dag/Input/Manifest]] · [[tools/Dag/Input/Scan]] · [[tools/Dag/Checks/Analysis]] · [[tools/Dag/Checks/Tiers]] · [[tools/Dag/Output/Report]] · [[tools/DagTest]]
