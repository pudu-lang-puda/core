---
title: "Get started"
description: "Install the core package, multiply two matrices, and build the program as a native executable."
---

# Get started

The core package is a library for numerical computing and machine learning, written in Pudu. This page takes you from an empty folder to a running program, and then to a native executable.

No release of the core package has been published yet, so the steps below install it straight from its repository.

## Requirements

- Pudu 0.1.5. The package declares `language = ">=0.1.5 <0.2.0"` in `pudu.toml`.
- macOS, Linux, or Windows for the CPU backend. Continuous integration runs on `ubuntu-24.04`, `macos-14`, and `windows-latest`.
- Optional: an Apple Silicon Mac for the Metal and Accelerate backend. See [Backends](backends.md).

## Create a project and install

Run these commands in a terminal. The first creates a Pudu project, and the third installs the core package into it.

```bash
pudu init my-app
cd my-app
pudu install https://github.com/pudu-lang-puda/core.git
```

The repository README shows `pudu add @pudu-lang-puda/core`. Pudu 0.1.5 has no `add` command and reports `unknown command 'add'`, so use `pudu install` as shown above.

## Multiply two matrices

Let `A` be a matrix with 2 rows and 3 columns, and `B` a matrix with 3 rows and 2 columns. Their product `C = A B` is a 2 by 2 matrix whose entries are `c_ij = sum_k a_ik b_kj`, a sum over the shared inner index. For the matrices below, the product works out as shown.

```text
A = | 1 2 3 |      B = | 1 0 |      C = A B = |  4  5 |
    | 4 5 6 |          | 0 1 |                | 10 11 |
                       | 1 1 |
```

Save the following program as `Quickstart.pudu`:

```pudu
module Quickstart

import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// The matrix product C = A B, for A in R^(2 x 3) and B in R^(3 x 2).
fn product() -> Result[Tensor, KitError] {
  let a = Tensors.fromValues(&[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], &[2, 3], Float64)?
  let b = Tensors.fromValues(&[1.0, 0.0, 0.0, 1.0, 1.0, 1.0], &[3, 2], Float64)?

  Linalg.matmul(&a, &b)
}

fn main() -> Int {
  match product() {
    case Ok(c) => {
      Io.writeLine(Tensors.describe(&c))
      Io.writeLine(Tensors.values(&c).toText())
      0
    }
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

The function `product` states the mathematics, and `main` decides what to do with the answer. `Linalg.matmul` returns a `Result`, because two matrices whose inner dimensions differ have no product. The `?` after a call passes such an error up to the caller.

Run it from the folder that contains the file:

```bash
pudu run Quickstart.pudu
```

```text
float64[2, 2] on cpu:0
[4.0, 5.0, 10.0, 11.0]
```

The first line gives the dtype, the shape, and the device of the result. The second lists its entries row by row, and they agree with the matrix worked out above.

## Build a native executable

The same program can be compiled through C11 into a native executable:

```bash
pudu build Quickstart.pudu --native
./Quickstart
```

The build writes an executable named after the program into the current folder. Running it prints the same two lines.

## Where to go next

- [Tensors](tensors.md) covers creating tensors, elementwise operations, products, and views.
- [Differentiation](differentiation.md) computes gradients and checks them numerically.
- [Training](training.md) fits a model with a module, a loss, and an optimizer.
- [Inference](inference.md) covers tokenizers, generation, and saved weights.
- [Limitations](limitations.md) lists what the package does not cover.
