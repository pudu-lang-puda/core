---
type: subsystem
units: [tools]
tags: [subsystem, gate]
aliases: [DAG Gate, Dag]
---

# Dependency gate

Cross-cutting. The tool `tools/Dag.pudu` reads `units.toml` and the import lines under `src/`, builds the dependency graph, and reports findings. The gate runs in CI as `pudu run tools/Dag.pudu check`, and its own suite as `pudu test tools/DagTest.pudu`.

## Structure

| Folder | Responsibility |
| --- | --- |
| Input | Reads the manifest and scans source imports. |
| Domain | The finding kinds, severities, and remedy table. |
| Graph | Graph algorithms over units. |
| Checks | Analysis checks and tier checks. |
| Output | The report. |

## What it enforces

The thirteen findings DAG001 to DAG013 in [[architecture/LAYERS]]: cycles, undeclared edges, layer order, internal access, planned units with source, external roots, unowned modules, manifest validity, and folder tiers.

## Key pages

- [[tools/_MOC]] lists the module pages of this gate.

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[architecture/QUALITY]]
- [[decisions/ADR-0001-single-package-internal-units]]
- [[decisions/ADR-0003-folder-tiers]]
