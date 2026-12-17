---
type: subsystem
units: [test]
tags: [subsystem, qualification]
aliases: [Tests, Qualification Suites]
---

# Qualification

Cross-cutting. The test suites under `test/Ai/` and the continuous integration workflow that runs them with every gate.

## Suites

| Suite | Covers |
| --- | --- |
| [[test/Ai/CoreTest]] | Dtypes, rounding, shapes, error rendering, validation rules, memory accounting, seeded streams. |
| [[test/Ai/TensorTest]] | Tensor construction, views, joins, elementwise and reduction kernels, runtime refusal, and the CPU options. |

Each suite follows the fact-record pattern in [[architecture/QUALITY]].

## Gates

The workflow runs check, format, lint, the dependency graph and its suite, and the tests, in that order. See [[architecture/QUALITY]].

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/QUALITY]]
