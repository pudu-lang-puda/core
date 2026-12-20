---
type: module
path: "@root/tools/Dag/Checks/Analysis.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tool, dependency-gate, checks, analysis]
aliases: [Dag.Checks.Analysis, gate judgement]
---

# Dag.Checks.Analysis

> /** @Tools.Dag.Checks.Analysis — joins declared and imported edges into one graph and judges it */

## Purpose

The judgement of the gate. It joins the edges the manifest declares with the edges the source imports observe, then produces one `Report`: the units, every edge, every finding, the strongly connected components, and a build order. It also answers the two query commands, the transitive requirements of a unit and the impact of changing units. It is the only module that decides what is an error.

## Interface

### Signatures

```pudu
export type Report = { units: Array[Str], edges: Array[Edge], findings: Array[Finding], components: Array[Array[Str]], order: Array[Str] }

export fn analyze(manifest: &Manifest, sources: &Array[Source]) -> Report
export fn ownerOf(specs: &Map[Str, Spec], path: Str) -> Option[Spec]
export fn impact(report: &Report, changed: &Array[Str]) -> Array[Str]
export fn requirements(report: &Report, name: Str) -> Array[Str]
export fn passed(report: &Report) -> Bool
```

The private `declaredEdges`, `unknownTargets`, `importEdges`, `allowedTargets`, `layering`, `unused`, `adjacencyOf`, `cycles`, `buildOrder`, and `indexOf` build the parts of the report.

### Governance

- Findings are emitted in a fixed order: manifest validation, unknown declared targets, import findings, layering, unused declarations, cycles. The diagnostics read in that order.
- A module belongs to the unit with the longest matching prefix. The package root `Kit` owns only the exact root module, so an unclaimed `Kit.X` module is an unowned-module finding rather than a fall-through to the entry unit.
- Cycles are searched over declared structural edges together with observed import edges.
- Layering and build order use declared structural edges only. An undeclared import therefore never reorders the build, but is still reported as undeclared.
- `passed` is true exactly when no fatal finding exists; advisory findings never fail the gate.

### Linkage

- **Requires:** [[tools/Dag/Checks/Tiers]] (`@root/wiki/tools/Dag/Checks/Tiers.md`), [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`), [[tools/Dag/Graph/Algorithms]] (`@root/wiki/tools/Dag/Graph/Algorithms.md`), [[tools/Dag/Input/Manifest]] (`@root/wiki/tools/Dag/Input/Manifest.md`).
- **Consumed by:** [[tools/Dag]] (`@root/wiki/tools/Dag.md`) for every command; [[tools/Dag/Output/Report]] (`@root/wiki/tools/Dag/Output/Report.md`) for the `Report` type; [[tools/DagTest]] (`@root/wiki/tools/DagTest.md`) for fixture judgements.

## Algorithm

1. Build the name list and the name-to-spec map from the manifest.
2. Turn every declared dependency into an edge, with its origin text (manifest file, unit, and category key).
3. For each source, find its owner. A module with no owner is an unowned-module finding and is skipped. A planned owner with source is a planned-has-source finding. Placement in an undeclared folder is checked by the tier module.
4. For each import of the source:
   - skip `Std` and `Core` roots;
   - a root other than `Kit` is an undeclared-external finding unless the owner lists it under `external`;
   - an `Kit` import with no owning unit is an unknown-unit finding;
   - an import that resolves to the same unit is checked for tier order and adds no edge;
   - an import of another unit adds an observed requires edge; if the provider is not among the owner's structural declared targets, it is an undeclared finding; if the import path contains the `Internal` segment, it is also a private-access finding.
5. Layering: for every structural declared edge, flag a target on a higher layer, or a same-layer target when that layer is isolated.
6. Unused: for every structural declared edge of an active unit that has source, flag the edge when no observed edge matches it; advisory.
7. Cycles: run the component search over structural declared edges plus observed edges; each component of more than one unit yields one cycle finding with the members and the edges inside them.
8. Build order: run Kahn's algorithm over structural declared edges, and map positions back to names.
9. Assemble the report: declared edges followed by observed edges, and the findings in the fixed order above.
10. `impact`: reverse the adjacency over the report's edges, mark everything reachable from the changed units, and keep the build order entries that are marked.
11. `requirements`: mark everything reachable from the named unit over the report's edges, and keep build-order entries that are marked and are not the unit itself.

## Negative Logic (Prohibited Paths)

- Do not add a finding without a kind in the domain table; every finding goes through the finding constructor.
- Do not let a dev or test edge license an import. `allowedTargets` reads structural categories only.
- Do not let an undeclared observed edge change the build order or the layering. Those stay on declared edges.
- Do not report a cycle from an edge to an unknown unit; the adjacency builder drops such edges.
- Do not bypass the tier check for imports inside the same unit.

## Edge Cases

- A dev-only dependency followed by a real import of that unit reports an undeclared finding, because only structural categories license imports. This is intended: a test dependency cannot justify production code.
- A cycle formed only by an undeclared import is reported as a cycle, with the undeclared edge named in its origins.
- `impact` and `requirements` read the report's edges, which include observed edges; a unit reached only through an import still appears.
- Units inside a cycle are absent from the build order. `impact` and `requirements` filter the build order, so a unit in a cycle never appears in their output, even when it is the changed unit or a dependency. Dependents outside the cycle that are not blocked still appear.
- `requirements` with a name that is not a unit: the name is not found, so the lookup falls back to position zero and the answer describes the first unit in the manifest. This is a defect; the decision is recorded in the Grill Log.
- Two units declaring the same module prefix make ownership depend on the iteration order of the spec map, because the owner search keeps the first longest match it sees. The manifest check reports duplicate unit names but not duplicate prefixes, so this case is currently unguarded; the gap is recorded for a follow-up rule.
- Advisory `DAG010` never affects `passed`.

## Depth

Deep. The public surface is five functions over one report type, and the private part holds the full judgement: ownership, import rules, layering, unused declarations, cycles, and order. Deletion test: removing it would leave the rules spread across the entry and the renderer, with no single definition of what fails the gate.

## Grill Log

- **Q:** Why search cycles over observed edges as well as declared ones?
  **A:** An undeclared import that closes a loop is still a loop, and the gate must report it as one. _Rationale:_ otherwise a developer could hide a cycle by not declaring the edge that creates it. _Rejected:_ cycles over declared edges only (undeclared loops would pass the cycle check and still fail the undeclared check, giving an incomplete diagnosis).
- **Q:** Why do layering and build order ignore observed edges?
  **A:** Layering and order describe the architecture the manifest declares; an observed edge is a violation to report, not a new position in the architecture. _Rationale:_ this keeps each undeclared import reported once, under its own code, instead of cascading into layer and order findings. _Rejected:_ ordering over observed edges (a single undeclared import would reshuffle the whole build plan).
- **Q:** Should a dev or test dependency license a production import?
  **A:** No. Only structural categories license imports, and a dev-only dependency followed by an import raises the undeclared finding. _Rationale:_ production code must not depend on what only tests may use. _Rejected:_ treating every declared category as permission (lets test-only links reach production code unnoticed).
- **Q:** Should a unit in a cycle appear in `impact` and `requirements`?
  **A:** Not in the current behavior; it is omitted because the output is filtered through the build order, which excludes cycles. _Rationale:_ this was accepted for the first version because a cyclic graph already fails the gate. _Rejected:_ none recorded; the change is an open improvement to list cyclic units separately in both answers.
- **Q:** What should `requirements` answer for an unknown unit name?
  **A:** An error, not the first unit's requirements. _Rationale:_ a silent substitute misleads the caller. _Rejected:_ the current fall-back to position zero.

## Variants

- A single merged graph for every category: rejected; see the category decision in [[tools/Dag/Domain/Model]].
- Checking layering on observed edges too: rejected for now, since undeclared imports are already reported and layering would double-report them.

## Referenced by

[[tools/Dag]] · [[tools/Dag/Output/Report]] · [[tools/DagTest]]
