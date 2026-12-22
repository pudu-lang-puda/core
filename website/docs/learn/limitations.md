---
title: "Limitations"
description: "The scope of the package and its known limitations, as stated in the README."
level: "background"
---

# Limitations

This page lists what the package covers today and what it does not. The statements come from the README and the unit summaries.

## Supported execution targets

- The CPU backend runs on macOS, Linux, and Windows, through vectorized `Std.Lanes` kernels. Continuous integration verifies it on `ubuntu-24.04`, `macos-15`, and `windows-latest`.
- The Apple Silicon GPU and the AMX and vDSP paths run on macOS, through the native library and `Kit.Metal.Backend.AccelerateOps`. See [Backends](backends.md).

## Known limitations

- **No CUDA support.** NVIDIA GPUs are not supported. A CUDA backend would follow the same structure as the Metal one, and it needs access to NVIDIA hardware for numerical qualification.
- **Storage width.** Reduced-precision dtypes are rounded to their value sets, but default host tensors are held in 64-bit lanes. Compact packing at the native width is available through `Kit.Tensor.Storage.Physical`, and device-resident buffers use the native width.
- **Distributed execution.** Replicas and the tensor and pipeline parallel schedules run in one process. `Kit.Distributed.Process` runs collectives between processes on one machine, over sockets. Nothing is qualified across several machines.
- **Scale.** The reference machine has 8 GB of memory. Pretrained-model validation covers models up to about 5 × 10^8 parameters, the size of Qwen2.5-0.5B-Instruct.

## Release status

No release has been published yet. The package version in source is 0.1.0. See [Project status](../foundation/status.md).

## Example programs are not API

The programs under `examples/` are illustrative. They are not part of the public API.
