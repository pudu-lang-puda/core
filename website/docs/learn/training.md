---
title: "Training"
description: "Fit a linear model by gradient descent with a module, a loss, and an optimizer, then find the parts a larger model needs."
---

# Training

Training searches for the parameters `θ` that minimize a loss `L(θ)`. Gradient descent takes repeated steps against the gradient, `θ ← θ - η ∇L(θ)`, where `η` is the learning rate. This page works through the smallest complete case and then points to the parts that larger models use.

## Linear regression

Given samples `(x_i, y_i)`, fit the model `ŷ = w x + b` by minimizing the mean squared error

```text
L(w, b) = (1/n) sum_i (w x_i + b - y_i)^2
```

The samples below lie exactly on `y = 2x + 1`, so the minimum is at `w = 2` and `b = 1`, where the loss is zero.

```pudu
module LinearRegression

import Std.Io as Io
import Kit.Autograd.Engine.Backward as Backward
import Kit.Autograd.Graph.Tape as Tape
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Losses.Regression as Regression
import Kit.Nn.Modules.Module {Module}
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store {Store}
import Kit.Nn.State.Store as Stores
import Kit.Optim.Engine.Optimizers as Optimizers
import Kit.Optim.Groups.Parameters as Parameters
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors

const EPOCHS: Int = 200
const LEARNING_RATE: Float64 = 0.1

/// The mean squared error of the model on (x, y), and its gradient for every parameter.
fn lossAndGradients(model: &Module, parameters: &Store, x: &Tensor, y: &Tensor) -> Result[(Float64, Store), KitError] {
  // A new tape for each step, with the parameters as its leaves.
  let (t0, bound) = Stores.bind(&Tape.empty(), parameters)
  let (t1, input) = Tape.constant(&t0, *x)
  let (t2, target) = Tape.constant(&t1, *y)

  // Forward pass.
  let start = Modules.Pass{tape: t2, bound: bound, settings: Modules.TRAINING, stream: Streams.seeded(0), prefix: "", updates: []}
  let (pass, prediction) = Modules.run(model, &start, &input)?
  let (t3, loss) = Regression.mse(&pass.tape, &prediction, &target)?

  // Backward pass.
  let (_, gradients) = Backward.backward(&t3, &loss)?

  Ok((Tensors.item(&loss.value)?, Stores.gradientsOf(&gradients, &bound, parameters)?))
}

/// Fits y = 2x + 1 from four noiseless samples.
fn run() -> Result[Int, KitError] {
  let x = Tensors.fromValues(&[-1.0, 0.0, 1.0, 2.0], &[4, 1], Float64)?
  let y = Tensors.fromValues(&[-1.0, 1.0, 3.0, 5.0], &[4, 1], Float64)?

  let (_, model) = Linear.create(&Streams.seeded(0), "linear", 1, 1, true, Float64)?
  let optimizer = Optimizers.create(Optimizers.Sgd, Parameters.Hyper{..Parameters.DEFAULT, learningRate: LEARNING_RATE}, &[])?

  var parameters = Modules.assemble(&model)
  var state = Optimizers.emptyState()

  for epoch in 0..EPOCHS {
    let (loss, gradients) = lossAndGradients(&model, &parameters, &x, &y)?
    let (updated, advanced) = Optimizers.apply(&optimizer, &parameters, &gradients, &state)?

    parameters = updated
    state = advanced

    if epoch % 50 == 0 { Io.writeLine("epoch " + epoch.toText() + "  loss " + loss.toText()) }
  }

  for name in Stores.names(&parameters) { Io.writeLine(name + " = " + Tensors.values(&Stores.get(&parameters, name)?).toText()) }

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

```text
epoch 0  loss 4.515211739169379
epoch 50  loss 9.816555174646413e-9
epoch 100  loss 3.4101962197617032e-15
epoch 150  loss 1.1846701917593645e-21
linear.weight = [2.000000000000013]
linear.bias = [0.9999999999999791]
```

The loss falls by at least six orders of magnitude every fifty steps, and the parameters agree with the exact solution to about fourteen digits.

## What each step does

1. `Stores.bind` places the parameters on a new tape, so that gradients can be computed for them.
2. `Modules.run` applies the model to the input, and `Regression.mse` compares the prediction with the target.
3. `Backward.backward` computes the gradients, and `Stores.gradientsOf` arranges them under the names of the parameters.
4. `Optimizers.apply` returns the updated parameters and the state of the optimizer.

Nothing is changed in place. A step takes parameters and returns new ones, so an earlier state can be kept, compared, or returned to.

## Larger models

A model with more parameters follows the same four steps, with other parts in each of them.

- **Modules.** [Kit.Nn](../api/nn/) has linear, convolutional, embedding, attention, recurrent, and normalization modules.
- **Losses.** `Kit.Nn.Losses.Classification` has `crossEntropyIndices` for class labels and next-token targets.
- **Optimizers.** [Kit.Optim](../api/optim/) creates `Sgd`, `Adam`, `AdamW`, `Lion`, `Lamb`, and others through the same `Optimizers.create`.
- **Clipping.** `Kit.Optim.Clipping.Gradients` limits gradients by global norm, by the norm of each tensor, or by value.
- **The trainer.** [Kit.Training](../api/training/) runs the loop for you with `Trainer.fit`, and continues from a checkpoint with `Trainer.resumeFit`.

The program `examples/MiniLlmTrainAndGenerate.pudu` in the repository trains a two-block language model this way, using cross entropy, AdamW, and clipping by global norm.

## Where to go next

The tests in [test/Kit/TrainingDevTest.pudu](https://github.com/pudu-lang-puda/core/blob/main/test/Kit/TrainingDevTest.pudu) show `Trainer.fit` and `Trainer.resumeFit` run over a list of batches. Continue with [Inference](inference.md) to generate text from a trained model.
