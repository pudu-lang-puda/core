# @pudu-lang-puda/core

Native AI and machine learning for Pudu: tensors, compute backends, differentiation, neural networks, data, models, training, and inference. The package is written in Pudu, with one module root, `Ai`.

The repository's design vault lives in [`wiki/`](wiki/00-INDEX.md). Read it before changing code.

## Install

Add the package to `pudu.toml` and install it:

```bash
pudu add @pudu-lang-puda/core
```

The package requires Pudu `>=0.1.4 <0.2.0`.

## Usage

```pudu
/** @Examples.Quickstart — the package entry, tensor creation, and a matrix product through the CPU kernels */
module Quickstart

import Std.Io as Io
import Ai
import Ai.Core.Types.DType as Dtypes
import Ai.Tensor.Construct.Create as Create
import Ai.Tensor.Ops.Linalg as Linalg
import Ai.Tensor.Storage.Tensor as Tensors

/// Builds an identity and a 2x2 matrix, multiplies them, and prints the release and the result description.
fn main() -> Int {
  let Ok(left) = Create.eye(2, Dtypes.Float32) else { return 1 }
  let Ok(right) = Create.arange(1.0, 5.0, 1.0, Dtypes.Float32) else { return 1 }
  let Ok(square) = Tensors.fromValues(&Tensors.values(&right), &[2, 2], Dtypes.Float32) else { return 1 }
  let Ok(product) = Linalg.matmul(&left, &square) else { return 1 }

  Io.writeLine("release " + Ai.version() + ", " + Ai.capabilities().length().toText() + " backend")
  Io.writeLine(Tensors.describe(&product))
  0
}
```

The same program lives in `examples/Quickstart.pudu`; CI runs every example.

## Units

The package is divided into units declared in [`units.toml`](units.toml). Layers run from 0 to 15, and a unit depends only on lower layers.

| Layer | Unit | Module | Status | Summary |
| --- | --- | --- | --- | --- |
| 0 | core | `Ai.Core` | active | Errors, dtypes, shapes, devices, precision, versions, validation |
| 0 | random | `Ai.Random` | active | Seeded, reproducible random streams |
| 0 | metrics | `Ai.Metrics` | active | Counters, memory accounting by category, trace events |
| 1 | tensor | `Ai.Tensor` | active | Strided tensors, views, broadcasting, reference kernels |
| 2 | compute | `Ai.Compute` | active | Backend contract, capability negotiation, backend registry |
| 3 | compute-cpu | `Ai.Cpu` | active | Native CPU backend over packed binary64 lanes |
| 3 | compute-metal | `Ai.Metal` | planned | Apple GPU backend (macos) |
| 4 | autograd | `Ai.Autograd` | planned | Reverse- and forward-mode differentiation |
| 5 | nn | `Ai.Nn` | planned | Modules, layers, parameters, state dictionaries |
| 5 | optim | `Ai.Optim` | planned | Optimizers, parameter groups, schedulers, gradient clipping |
| 6 | tokenizers | `Ai.Tokenizers` | planned | Byte-level BPE, WordPiece, Unigram tokenizers |
| 7 | safetensors | `Ai.Safetensors` | planned | Safetensors reading and writing with bounded headers |
| 15 | entry | `Ai` | active | Version, default runtime, capability report |

## Development

Run the gates before opening a pull request. They match the continuous integration workflow.

```bash
pudu check $(find src test tools examples -name '*.pudu')
pudu fmt --check src test tools examples
pudu lint src test tools examples
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
pudu run examples/Quickstart.pudu
```

Contributions go through `feature/<issue>-<slug>` branches into `dev`. See [CONTRIBUTING.md](CONTRIBUTING.md). Security reports follow [SECURITY.md](SECURITY.md). Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

[Apache-2.0](LICENSE).
