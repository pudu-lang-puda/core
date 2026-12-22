---
title: "Convolution and pooling"
description: "Compute the output size of a convolution, apply a Sobel kernel that finds a brightness step, reduce the result with max pooling, and read the signs of the output."
level: "intermediate"
---

# Convolution and pooling

A convolution applies the same small set of weights at every position of an image. Each output value is a weighted sum of a patch of the input. Because the weights are shared across positions, a convolution finds the same pattern wherever it occurs. Pooling then summarizes a neighbourhood of outputs by its largest value. The layers are in the [neural network unit](../api/nn/). This tutorial works through a one-channel image with a step in brightness, so that each number in the output can be checked by hand.

## The mathematics

Let the input have height `n`, the kernel have size `k`, the padding be `p`, the stride be `s`, and the dilation be `d`. The number of output positions along one axis is

```text
(n + 2p - d (k - 1) - 1) / s + 1
```

With no padding, unit stride, unit dilation, and a kernel of size three, a row of six values gives `(6 - 2 - 1) / 1 + 1 = 4` outputs, and five rows give three.

The output at a position is the sum of each kernel weight times the input value under it. The kernel is not flipped before the sum, so the operation is cross-correlation. The output below confirms this convention.

The horizontal Sobel kernel has rows `-1, 0, 1`, `-2, 0, 2`, and `-1, 0, 1`. It subtracts the left column from the right column of a three by three patch, with weight two on the middle row. On a flat patch the response is zero. On a patch where the left column is zero and the right column is one, the response is `1 + 2 + 1 = 4`.

Max pooling of size `2` and stride `1` takes the largest of each two by two block of its input. Its output has `(n - 2) / 1 + 1` positions along each axis.

## The program

The image has one channel and five rows of six columns. Its left three columns are zero and its right three columns are one, so the brightness steps from zero to one between columns two and three. The program sets the weights of a three by three convolution to the Sobel kernel, applies it, and then applies max pooling. It prints the shape and the values of each result.

```pudu
module EdgeDetector

import Std.Io as Io
import Kit.Autograd.Graph.Tape as Tape
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.Layers.Conv as Conv
import Kit.Nn.Layers.Pool as Pool
import Kit.Nn.Modules.Module {Module}
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store {Store}
import Kit.Nn.State.Store as Stores
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Layout.View as View
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// The answer of a module that is not being trained.
fn apply(model: &Module, parameters: &Store, x: &Tensor) -> Result[Tensor, KitError] {
  let (t0, bound) = Stores.bind(&Tape.empty(), parameters)
  let (t1, input) = Tape.constant(&t0, *x)
  let (_, output) = Modules.evaluate(model, &t1, &bound, &input)?

  Ok(output.value)
}

/// Prints each row of a one-channel image.
fn show(name: Str, image: &Tensor) -> Result[(), KitError] {
  let plane = View.select(&View.select(image, 0, 0)?, 0, 0)?

  Io.writeLine(name + " " + image.shape.toText())

  for row in 0..plane.shape[0] { Io.writeLine("  " + Tensors.values(&View.select(&plane, 0, row)?).toText()) }

  Ok(())
}

fn run() -> Result[Int, KitError] {
  // One image, one channel, five rows, six columns: dark on the left, bright on the right.
  let row = [0.0, 0.0, 0.0, 1.0, 1.0, 1.0]
  let image = Tensors.fromValues(&row.concat(row).concat(row).concat(row).concat(row), &[1, 1, 5, 6], Float64)?

  // A 3 x 3 convolution whose weights are set by hand to the horizontal Sobel kernel.
  let (_, conv) = Conv.create2d(&Streams.seeded(0), "edge", 1, 1, &[3, 3], &[1, 1], &[0, 0], &[1, 1], false, Float64)?
  let sobel = Tensors.fromValues(&[-1.0, 0.0, 1.0, -2.0, 0.0, 2.0, -1.0, 0.0, 1.0], &[1, 1, 3, 3], Float64)?
  let weights = Modules.assemble(&conv)
  let parameters = Stores.replace(&weights, Stores.names(&weights)[0], sobel)?

  let edges = apply(&conv, &parameters, &image)?
  let pooled = apply(&Pool.maxPool2d("pool", 2, 1, 0), &Stores.empty(), &edges)?

  show("edges ", &edges)?
  show("pooled", &pooled)?

  Ok(0)
}

fn main() -> Int {
  match run() {
    case Ok(code) => code
    case Err(problem) => {
      Io.writeErrorLine(problem.message)
      1
    }
  }
}
```

Expected output:

```text
edges  [1, 1, 3, 4]
  [0.0, 4.0, 4.0, 0.0]
  [0.0, 4.0, 4.0, 0.0]
  [0.0, 4.0, 4.0, 0.0]
pooled [1, 1, 2, 3]
  [4.0, 4.0, 4.0]
  [4.0, 4.0, 4.0]
```

## What the output shows

The edge output has shape `[1, 1, 3, 4]`: one batch, one channel, three rows, and four columns. The sizes match the formula, since six columns minus two gives four and five rows minus two gives three.

Each row of the edge output reads `0.0, 4.0, 4.0, 0.0`. The first output position covers columns zero to two, which are all zero, so its response is zero. The second covers columns one to three, where the right column is one, so the response is `4.0`. The third covers columns two to four, and again the right column is one and the left is zero. The fourth covers columns three to five, where the left column is already one, so the response is zero.

The sign matters. The response is positive where the brightness rises from left to right. Had the kernel been flipped, the response at the step would have been `-4.0`. The program does not flip the kernel, and the output shows the positive sign.

The pooled output has shape `[1, 1, 2, 3]`, which the formula gives for a pool of size two and stride one. Every value is `4.0`, because every two by two block of the edge output contains a `4.0`. Pooling keeps the strong response and discards the position of the zeros beside it.

## Use it in your project

Create a convolution with `Conv.create2d`, passing a seeded stream, a name, the channels in and out, the kernel size, the stride, the padding, the dilation, and whether it has a bias. The sizes are lists, one entry for each spatial axis. Create a pooling layer with `Pool.maxPool2d`. The program sets the weights by hand only to show the arithmetic. In a network you let training set the weights, and the Sobel kernel is one of many patterns a trained kernel can resemble.

Check the shape of every layer before you train. A wrong padding or stride changes the number of positions, and the error appears later in the network if you do not check it.

## Exercises

1. Predict the output shape of a convolution with a kernel of size five, no padding, unit stride, applied to an input of ten by ten. Use the formula.
2. Predict the output shape with padding one and a kernel of size three on the same ten by ten input. Explain why the padding keeps the size.
3. Predict the response at the second output position if the image's step went from one to zero instead of zero to one. Use the sign argument from the output section.

## Where to go next

- [Tensors](tensors.md) explains the shapes that the layers read and write.
- [Attention from first principles](attention.md) shows another way to combine values by weights.
- [A first neural network](networks.md) introduces the layers and activations that a convolution is used with.
- [Training](training.md) explains how the weights of a convolution are learned.
- The [neural network unit](../api/nn/) lists the convolution and pooling layers.
