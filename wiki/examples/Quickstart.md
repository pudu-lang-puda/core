---
type: module
path: "@root/examples/Quickstart.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
seam: "[[src/Kit|Ai entry]]"
tags: [module, example, qualification]
aliases: [Quickstart, Quickstart example]
---

# Quickstart example

> /** @Examples.Quickstart: the package entry, tensor creation, and a matrix product through the CPU kernels */

## Purpose

The smallest complete program that consumes the package through its public modules. It creates an identity matrix and a 2x2 matrix, multiplies them through the CPU kernels, and prints the release, the backend count, and a description of the product. It exists so that a reader can see the public surface working end to end, and so that CI fails when that surface stops compiling or running. The example holds no logic of its own beyond composition.

## Interface

### Signatures

```pudu
fn main() -> Int
```

The program takes no arguments. It returns `0` when every step succeeds and `1` when any creation or product step returns an error.

### Governance

- The example imports only public modules: the entry `Kit`, the dtype, construction, linear algebra, and storage modules.
- Every fallible step uses `let Ok(...) = ... else { return 1 }`. No step unwraps a result.
- The printed text is the only output. The example writes nothing else and keeps no state.

### Linkage

- **Requires:** [[src/Kit|Ai entry]] (`version`, `capabilities`), the dtype module (`Float32`), the construction module (`eye`, `arange`), the linear algebra module (`matmul`), and the storage module (`fromValues`, `values`, `describe`).
- **Consumed by:** the CI job that runs every file under `examples/`, and the README usage section, which reproduces the file verbatim.

## Algorithm

1. Build a 2x2 identity matrix with `eye` in `Float32`. Return `1` on error.
2. Build the sequence 1.0, 2.0, 3.0, 4.0 with `arange`, then read its values and reshape them to the shape `[2, 2]`. Return `1` on error.
3. Multiply the identity by the square with `matmul`. Return `1` on error.
4. Print the release and the backend count on one line.
5. Print the description of the product.
6. Return `0`.

## Negative Logic (Prohibited Paths)

- Do NOT replace the early `return 1` exits with `unwrap` or with a panic; a failed step must surface as a nonzero exit.
- Do NOT add a backend selection or a fallback policy here; the example uses the default runtime through the entry only.
- Do NOT import internal units such as the backend registry or the CPU kernels directly; the example demonstrates the public path.
- Do NOT write files, read input, or depend on the host clock; the output must be identical on every run.

## Edge Cases

- `arange` with a step that does not divide the range evenly is not exercised; the values are chosen so the element count is exactly four.
- The backend count is printed from `capabilities()`, which reports one entry on the default runtime. A change to the default runtime changes this line and nothing else.
- The release string comes from the version constant, so a version bump changes the first line without touching this file.

## Depth

DEPTH: shallow by design. The file is a script, not a module, and its value is the reader's ability to follow one path from import to output. Its deletion test fails in the right direction: without it, no single file shows the public surface working, and CI has no example to run.

## Grill Log

- **Q:** Should the example exercise the runtime directly instead of the entry? **[RESOLVED]**
  **A:** No. The entry is the path most consumers use, so the example shows it. _Rationale:_ a reader copying the example copies the supported route. _Rejected:_ building a runtime by hand in the example.
- **Q:** Should the example print the full tensor values? **[RESOLVED]**
  **A:** No. The description is stable across backends, while raw element printing would tie the example to formatting. _Rejected:_ printing every element.

## Referenced by

[[examples/_MOC|Examples]] · [[src/Kit|Ai entry]] · [README](../../README.md)
