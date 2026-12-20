---
type: moc
tags: [moc, subsystem]
aliases: [Subsystems, Bounded Contexts]
---

# Subsystems

Bounded contexts of the package. Most follow a layer of [[architecture/LAYERS]]; two cover the gate and the qualification work that spans them.

| Page | Covers | Layer |
| --- | --- | --- |
| [[subsystems/Foundation]] | Errors, dtypes, shapes, devices, precision, validation, randomness, accounting | 0 |
| [[subsystems/Numerical primitives]] | Tensors, views, construction, elementwise, reductions, joins | 1 |
| [[subsystems/Execution abstractions]] | The backend contract and the runtime that dispatches to it | 2 |
| [[subsystems/Hardware backends]] | The CPU backend and the planned Metal backend | 3 |
| [[subsystems/Differentiation]] | Tape-recorded reverse-mode differentiation and gradient checking | 4 |
| [[subsystems/Neural primitives]] | Modules, layers, losses, optimizers, schedulers, clipping, parameter groups | 5 |
| [[subsystems/Entry]] | The package root: version, default runtime, capability report | 15 |
| [[subsystems/Dependency gate]] | The DAG tool that enforces layers, tiers, and manifests | cross-cutting |
| [[subsystems/Qualification]] | Test suites, fact records, and CI | cross-cutting |

## Referenced by

- [[00-INDEX]]
- [[architecture/_MOC]]
