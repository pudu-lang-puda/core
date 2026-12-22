---
title: "A first neural network"
description: "Show that a linear model cannot learn exclusive or, add one hidden layer with a tanh activation, count the parameters, and train the network with Adam."
level: "intermediate"
---

# A first neural network

The exclusive or function takes two binary inputs and returns one when exactly one of them is one. It is the smallest problem that a single linear model cannot solve. Its four cases cannot be separated by a straight line. A network with one hidden layer can solve it. This tutorial shows both facts with the layers in the [neural network unit](../api/nn/) and trains the network with the optimizers in the [optimization unit](../api/optim/).

## The mathematics

The data has four points, each with two inputs and a target:

```text
(0, 0) -> 0
(0, 1) -> 1
(1, 0) -> 1
(1, 1) -> 0
```

A linear model predicts `w_1 x_1 + w_2 x_2 + b`. The loss used here is the mean squared error, `(1/4) * sum of (prediction - target)^2`. The best constant prediction for targets `0, 1, 1, 0` is their mean, `0.5`, and its loss is `(0.25 + 0.25 + 0.25 + 0.25) / 4 = 0.25`. Setting the gradient of the loss to zero shows that the residuals must be uncorrelated with each input. For these targets the only such fit is the constant `0.5`, whose residuals of plus and minus one half cancel against each input. No choice of `w_1`, `w_2`, and `b` does better.

A hidden layer computes `h = tanh(W x + c)` with eight hidden units, and an output layer computes `y = v h + d`. Counting the weights and biases: the hidden layer has two inputs for each of eight units, so `2 * 8 = 16` weights and `8` biases. The output layer has `8` weights and `1` bias. The total is `2 * 8 + 8 + 8 + 1 = 33`.

## The program

The program trains the linear model and the network on the same four points. Each is trained for four hundred steps with Adam at a learning rate of `0.05`, and each prints its parameter count, its final loss, and its four predictions.

```pudu
module Xor

import Std.Fmt as Fmt
import Std.Io as Io
import Kit.Autograd.Engine.Backward as Backward
import Kit.Autograd.Graph.Tape as Tape
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.Layers.Activation as Activation
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Losses.Regression as Regression
import Kit.Nn.Modules.Compose as Compose
import Kit.Nn.Modules.Module {Module}
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store as Stores
import Kit.Optim.Engine.Optimizers as Optimizers
import Kit.Optim.Groups.Parameters as Parameters
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// Trains a model on (x, y) and returns its last loss and its predictions.
fn train(model: &Module, x: &Tensor, y: &Tensor, steps: Int) -> Result[(Float64, Array[Float64]), KitError] {
  let optimizer = Optimizers.create(Optimizers.Adam, Parameters.Hyper{..Parameters.DEFAULT, learningRate: 0.05}, &[])?

  var parameters = Modules.assemble(model)
  var state = Optimizers.emptyState()
  var last = (0.0, [0.0])

  for _ in 0..steps {
    let (t0, bound) = Stores.bind(&Tape.empty(), &parameters)
    let (t1, input) = Tape.constant(&t0, *x)
    let (t2, target) = Tape.constant(&t1, *y)
    let (pass, prediction) = Modules.run(model, &Modules.begin(&t2, &bound, Modules.TRAINING, Streams.seeded(0)), &input)?
    let (t3, loss) = Regression.mse(&pass.tape, &prediction, &target)?
    let (_, gradients) = Backward.backward(&t3, &loss)?
    let (updated, advanced) = Optimizers.apply(&optimizer, &parameters, &Stores.gradientsOf(&gradients, &bound, &parameters)?, &state)?

    last = (Tensors.item(&loss.value)?, Tensors.values(&prediction.value))
    parameters = updated
    state = advanced
  }

  Ok(last)
}

fn report(name: Str, model: &Module, x: &Tensor, y: &Tensor) -> Result[(), KitError] {
  let (loss, predictions) = train(model, x, y, 400)?

  Io.writeLine(name + "  parameters " + Modules.parameters(model).toText() + "  loss " + digits(loss) + "  predictions " + predictions.map(digits).join("  "))

  Ok(())
}

fn run() -> Result[Int, KitError] {
  let x = Tensors.fromValues(&[0.0, 0.0, 0.0, 1.0, 1.0, 0.0, 1.0, 1.0], &[4, 2], Float64)?
  let y = Tensors.fromValues(&[0.0, 1.0, 1.0, 0.0], &[4, 1], Float64)?

  // A linear model, and the same width of output behind eight hidden units.
  let (s1, line) = Linear.create(&Streams.seeded(3), "line", 2, 1, true, Float64)?
  let (s2, hidden) = Linear.create(&s1, "hidden", 2, 8, true, Float64)?
  let (_, output) = Linear.create(&s2, "output", 8, 1, true, Float64)?
  let network = Compose.sequential("network", &[hidden, Activation.tanh("tanh"), output])?

  report("linear ", &line, &x, &y)?
  report("network", &network, &x, &y)?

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
linear   parameters 3  loss 0.2500  predictions 0.5000  0.5000  0.5000  0.5000
network  parameters 33  loss 0.0000  predictions 0.0000  1.0000  1.0000  0.0000
```

## What the output shows

The linear model has three parameters, two weights and a bias. Its loss is `0.2500`, and all four of its predictions are `0.5000`. This is the constant fit that the mathematics predicts. More steps do not change it, because the constant is the best the model can do.

The network has `33` parameters, as the count above gives. After four hundred steps its loss is `0.0000` to four decimals, and its predictions are `0.0000`, `1.0000`, `1.0000`, and `0.0000`. The network has learned the exclusive or function. The order of the predictions follows the order of the four points in the program.

The same training loop serves both models. The loop builds the loss from the current parameters, computes gradients with the backward pass, and applies one Adam update. Only the model changes between the two calls.

## Use it in your project

Create each layer with `Linear.create`, passing a seeded stream, a name, the number of inputs, and the number of outputs. Combine the layers with `Compose.sequential` and an activation such as `Activation.tanh`. The parameter count is read with `Modules.parameters`. Train by building a tape, running the model, computing the loss with `Regression.mse`, taking gradients with `Backward.backward`, and applying `Optimizers.apply`. For real data, the loop in [training](training.md) does these steps for you.

Two points matter when you apply this to new data. The initial weights come from the seed, so repeat the run with a few seeds before you judge a model. And a training loss near zero on four points says nothing about a larger sample. Keep a held-out sample to judge the result.

## Exercises

1. Predict the parameter count of a network with three inputs, four hidden units, and two outputs. Use the same rule as in the mathematics section.
2. The linear model's loss is `0.25`. Predict the loss of a model that always predicts `1.0`. Use the targets to compute it.
3. Explain why the network needs a nonlinear activation. Use the mathematics above: what would the hidden layer compute if `tanh` were replaced by the identity?

## Where to go next

- [Classification](classification.md) trains a model with a cross-entropy loss on three classes.
- [Optimizers and schedules](optimizers.md) compares Adam with plain gradient descent on one problem.
- [Datasets and batches](data.md) shows how larger samples are fed to the loop.
- [The training loop](trainer.md) runs the same steps with validation and a schedule.
- The [neural network unit](../api/nn/) lists every layer and activation.
