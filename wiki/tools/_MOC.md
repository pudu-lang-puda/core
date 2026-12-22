---
type: moc
subsystem: "[[Dependency gate]]"
fidelity: Active
tags: [moc, tool, dependency-gate]
aliases: [Dependency gate, tools MOC]
---

# Dependency gate (tools MOC)

The dependency gate judges the unit graph of this package. It reads `units.toml` (sixteen ranked layers, thirteen units, layer three isolated for hardware backends) and the `.pudu` sources under `src/`, then reports cycles, undeclared and private imports, layer and folder-tier violations, and build order. Run from the package root with `pudu run tools/Dag.pudu check`.

Dependency categories are never merged. Dev and test edges are listed but do not shape cycles, layering, or build order. Every finding kind has one code from DAG001 to DAG013 with a severity and remedy in the domain table.

## Pages

| Page | Summary |
| --- | --- |
| [[tools/Dag]] | Command entry: reads the manifest and sources, dispatches check, graph, order, impact, and requires. |
| [[tools/Dag/Domain/Model]] | Gate vocabulary: categories, layers, unit specs, sources, and the finding table of codes, severities, and remedies. |
| [[tools/Dag/Graph/Algorithms]] | Integer-indexed graph kernels: strongly connected components, dependencies-first order, reversal, reachability, cycle path. |
| [[tools/Dag/Input/Manifest]] | Reads `units.toml` into layers and unit specs and validates each entry through the package's validation rules (DAG011). |
| [[tools/Dag/Input/Scan]] | Finds `.pudu` sources and reads each module declaration and its import lines with line numbers. |
| [[tools/Dag/Checks/Analysis]] | Joins declared and observed edges and produces the judged report: findings, components, build order, impact, requirements. |
| [[tools/Dag/Checks/Tiers]] | Enforces folder order inside a unit (DAG012, DAG013); the unit root module is the facade above every tier. |
| [[tools/Dag/Output/Report]] | Renders the judged report as diagnostic lines with remedies, and as the machine-readable graph document. |
| [[tools/DagTest]] | Gate suite: fixture graphs that assert the codes, cycle path, algorithm facts, and tier rules. |
| [[tools/Measure]] | Median time of nine float32 kernels, run by the interpreter and built with `--native`, for the measurements page. |

## Reading order

1. [[tools/Dag/Domain/Model]] for the vocabulary and codes.
2. [[tools/Dag/Checks/Analysis]] for the judgement.
3. [[tools/Dag]] for the commands.

## Open items

- The query commands answer for position zero when given an unknown unit name; the analysis page records the required change to refuse it.
- Units in a cycle are absent from `impact` and `requires` answers.
- No fixture covers the renderer, the scanner, or DAG008 and DAG010.
- Two units declaring the same module prefix are not guarded.
