---
type: subsystem
layer: 15
units: [entry]
tags: [subsystem, entry]
aliases: [Layer 15, Package Entry]
---

# Entry

Layer 15. The package root, module `Kit`. It is a facade: it exports the version, the default runtime, and the capability report, and holds no kernels of its own.

## Surface

| Export | Result |
| --- | --- |
| `version()` | The release string from [[src/Kit/Core/Constants/Version]]. |
| `runtime()` | A runtime holding the CPU backend, with refusal as its fallback. |
| `capabilities()` | The capability records of every backend in the default runtime. |

## Key pages

- [[src/Kit]] is the facade.

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- Repository README (root `README.md`)
