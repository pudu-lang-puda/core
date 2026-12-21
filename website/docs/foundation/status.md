---
title: "Project status"
description: "The release status, version, supported systems, and the parts of the core package that are ready to try."
---

# Project status

The core package has no release yet. The version in source is 0.1.0. Use it to try the library, and treat its interfaces as subject to change, because the repository does not state a compatibility promise.

## Release

No release has been published. The package declares `version = "0.1.0"` in `pudu.toml`, and the entry unit reports the same version from `VERSION` in `src/Kit/Core/Constants/Version.pudu`. Install the package from its repository, as described in [Get started](../learn/get-started.md).

## Ready to try

- The tensor, autograd, and training paths shown in [Tensors](../learn/tensors.md), [Differentiation](../learn/differentiation.md), and [Training](../learn/training.md).
- The programs in the `examples/` folder of the repository.
- The CPU backend, which continuous integration verifies on three operating systems.

## What may change

The repository does not state a compatibility promise for the 0.1.0 interfaces. Every export carries `@since("0.1.0")`, which records when it was added and does not promise that it will stay the same. Examples are illustrative and are not part of the API.

## Supported systems

| Target | Systems | Status |
| --- | --- | --- |
| CPU backend | macOS, Linux, Windows | Verified in continuous integration on `ubuntu-24.04`, `macos-14`, and `windows-latest` |
| Metal and Accelerate backend | macOS on Apple Silicon | Built from `native/metal/build.sh`; the GPU is not available inside macOS sandboxes |
| CUDA | None | Not supported |

Pudu 0.1.5 is required. The package declares `>=0.1.5 <0.2.0`.

For the known limits of the package, see [Limitations](../learn/limitations.md).
