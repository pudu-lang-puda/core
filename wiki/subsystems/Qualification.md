---
type: subsystem
units: [test]
tags: [subsystem, qualification]
aliases: [Tests, Qualification Suites]
---

# Qualification

Cross-cutting. The test suites under `test/Kit/` and the continuous integration workflow that runs them with every gate.

## Suites

| Suite | Covers |
| --- | --- |
| [[test/Kit/CoreTest]] | Dtypes, rounding, shapes, error rendering, validation rules, memory accounting, seeded streams. |
| [[test/Kit/TensorTest]] | Tensor construction, views, joins, elementwise and reduction kernels, runtime refusal, and the CPU options. |
| [[test/Kit/AutogradTest]] | Tape-recorded operations, hand-derived gradients, accumulation, pause, higher-order backward, and central-difference gradient checking. |
| [[test/Kit/NnTest]] | Parameter stores, seeded initialization, activations, dropout, layers, window geometry, pooling, normalization, composition, attention, recurrence, and losses. |
| [[test/Kit/OptimTest]] | Learning-rate schedules, gradient clipping, parameter groups, validation codes, and all ten optimizer update rules. |

Each suite follows the fact-record pattern in [[architecture/QUALITY]].

## Gates

The workflow runs check, format, lint, the dependency graph and its suite, and the tests, in that order. Text is checked out with LF on every platform through `.gitattributes`, so the lock file and the formatter compare equal bytes on Windows. See [[architecture/QUALITY]].

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/QUALITY]]
