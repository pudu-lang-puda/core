---
title: "The training loop"
description: "Run a training loop with validation, a warmup and cosine schedule, clipping by global norm, and a resumed run that reproduces the weights of an uninterrupted one."
level: "intermediate"
---

# The training loop

A training loop repeats three things: a pass over the training batches, an update of the weights after each batch, and a check on a held-out sample. The loop also needs a schedule for the learning rate and a limit on the size of each update. [Kit.Training](../api/training/) runs all of this in one call, and records what happened at the end of each epoch. This tutorial fits a small network to a curve, records the history of the run, and resumes a run halfway through.

## The mathematics

The task is to fit `sin(x)` on the interval from `-3` to `3`. The network maps one input to one output through sixteen hidden units with a tanh activation, and the loss is the mean squared error between its output and the target.

Gradient clipping by global norm rescales the whole gradient when its size is too large. Let `g` be the vector of all gradient entries. If `||g||` is greater than a limit `c`, the update uses `g c / ||g||` instead. The direction of the step is kept, and only its length is limited.

The learning rate follows the warmup and cosine schedule from [optimizers and schedules](optimizers.md). With four batches in each epoch, step number `t` counts batches from the start of the run. The rate in the epoch log is the rate at the last step of that epoch.

A resumed run is the same computation continued. It needs the weights, the optimizer state, the step count, and the loss scaler, so that the next update is the one the uninterrupted run would have made.

## The program

The program builds forty samples of `sin(x)`, holds out one fifth, and trains for sixty epochs with the AdamW rule. It prints the record for four epochs. It then trains for thirty epochs, resumes for thirty more from the saved state, and compares the weights of the two runs.

```pudu
module TrainerLoop

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Data.Loader.Dataset {Batch, Sample}
import Kit.Data.Loader.Dataset as Datasets
import Kit.Data.Schemas.Loader {LoaderConfig}
import Kit.Nn.Layers.Activation as Activation
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Losses.Regression as Regression
import Kit.Nn.Modules.Compose as Compose
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store as Stores
import Kit.Optim.Clipping.Gradients as Clipping
import Kit.Optim.Engine.Optimizers as Optimizers
import Kit.Optim.Groups.Parameters as Parameters
import Kit.Optim.Schedule.Rates as Rates
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Storage.Tensor as Tensors
import Kit.Training.Config.Options as Options
import Kit.Training.Config.Options {TrainerConfig}
import Kit.Training.Engine.Trainer {LossInput}
import Kit.Training.Engine.Trainer as Trainer

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// Samples of sin(x) on [-3, 3].
fn curve(count: Int) -> Result[Array[Sample], KitError] {
  var found: Array[Sample] = []

  for i in 0..count {
    let x = 6.0 * F.fromInt(i) / F.fromInt(count - 1) - 3.0

    found = found.push(Sample{features: Tensors.fromValues(&[x], &[1], Float64)?, label: Tensors.fromValues(&[F.sin(x)], &[1], Float64)?})
  }

  Ok(found)
}

fn run() -> Result[Int, KitError] {
  let (training, held) = Datasets.split(&Datasets.fromSamples(curve(40)?), 0.8, 1)?
  let loader = LoaderConfig{batchSize: 8, shuffle: true, dropLast: false, seed: 2}
  let trainBatches = Datasets.batches(&training, loader)?
  let heldBatches = Datasets.batches(&held, loader)?

  let (s1, hidden) = Linear.create(&Streams.seeded(4), "hidden", 1, 16, true, Float64)?
  let (_, output) = Linear.create(&s1, "output", 16, 1, true, Float64)?
  let model = Compose.sequential("network", &[hidden, Activation.tanh("tanh"), output])?

  let loss = |given: LossInput| Regression.mse(&given.tape, &given.prediction, &given.target)
  let optimizer = Optimizers.create(Optimizers.AdamW, Parameters.Hyper{..Parameters.DEFAULT, learningRate: 0.03}, &[])?
  let schedule = Rates.warmupCosine(0.03, 10, 240, 0.001)
  let clip = Clipping.globalNorm(1.0)
  let start = Modules.assemble(&model)

  // Sixty epochs in one run.
  let whole = Trainer.fit(&model, &start, &trainBatches, &heldBatches, loss, &optimizer, &schedule, &clip, TrainerConfig{..Options.DEFAULT, epochs: 60})?

  for epoch in [0, 20, 40, 59] {
    let log = whole.history[epoch]

    Io.writeLine("epoch " + epoch.toText() + "  training " + digits(log.trainLoss) + "  held out " + digits(log.valLoss) + "  rate " + digits(log.learningRate))
  }

  // Thirty epochs, then thirty more from where they stopped.
  let half = TrainerConfig{..Options.DEFAULT, epochs: 30}
  let first = Trainer.fit(&model, &start, &trainBatches, &heldBatches, loss, &optimizer, &schedule, &clip, half)?
  let resumed = Trainer.resumeFit(&model, &first.params, &first.optState, &first.scaler, first.finalStep, 30, &trainBatches, &heldBatches, loss, &optimizer, &schedule, &clip, half)?

  Io.writeLine("steps " + whole.finalStep.toText() + " and " + resumed.finalStep.toText())

  for name in Stores.names(&start) {
    let same = Tensors.values(&Stores.get(&whole.params, name)?) == Tensors.values(&Stores.get(&resumed.params, name)?)

    Io.writeLine(name + " is identical after resuming: " + same.toText())
  }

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
epoch 0  training 0.2863  held out 0.1257  rate 0.0120
epoch 20  training 0.0210  held out 0.0300  rate 0.0234
epoch 40  training 0.0127  held out 0.0140  rate 0.0083
epoch 59  training 0.0111  held out 0.0121  rate 0.0010
steps 240 and 240
network.hidden.weight is identical after resuming: true
network.hidden.bias is identical after resuming: true
network.output.weight is identical after resuming: true
network.output.bias is identical after resuming: true
```

## What the output shows

The log has one line for each of the epochs `0`, `20`, `40`, and `59`. The training loss falls from `0.2863` to `0.0111`. The held-out loss falls from `0.1257` to `0.0121`. The two track each other closely, which means the network is not memorizing the training points.

The rate column shows the schedule. It rises to `0.0120` in the first epoch, which is the warmup value at the last step of that epoch: with four batches per epoch, the fourth step of a ten-step warmup of peak `0.03` is `0.03 * 4 / 10 = 0.012`. At epoch twenty the rate is `0.0234`, and at epoch fifty-nine it has fallen to the floor `0.0010`.

The line `steps 240 and 240` shows that the uninterrupted run and the resumed run took the same number of updates. The last four lines name each parameter of the network and print `true`, so every weight and bias is equal in the two runs. The equality is exact, not approximate. The resumed run starts from the weights, optimizer state, step count, and scaler that the first run returned, and the output confirms that its final weights match.

## Use it in your project

Describe the run with a `TrainerConfig` record. Start from `Options.DEFAULT` and change the epochs. Pass the model, its starting parameters, the training and held-out batches, a loss function, an optimizer, a schedule, and a clipping rule. `Trainer.fit` returns the final parameters, the history, and the final step. To stop and resume, keep the parameters, the optimizer state, the scaler, and the final step, then call `Trainer.resumeFit` with the number of further epochs. The program shows the arguments in order.

Do not judge a run by its training loss alone. Use the held-out loss in the history to choose when to stop, and keep the test sample for the final report only.

## Exercises

1. The program holds out one fifth of forty samples. Predict the number of training samples and the number of held-out samples, and check against the source of the split in the program.
2. Predict the rate at the last step of the second epoch, using the warmup of ten steps and four batches per epoch. Check the printed value of the epoch-zero rate in the same way.
3. Suppose a run is stopped after epoch thirty and resumed without its optimizer state. Explain why the resumed weights would then differ from the uninterrupted weights, using the list of what a resumed run needs.

## Where to go next

- [Datasets and batches](data.md) explains how the training batches are built.
- [Optimizers and schedules](optimizers.md) explains the rates and the update rules.
- [A first neural network](networks.md) shows the same loss and model without the loop.
- [Saving and loading weights](saving-models.md) keeps a trained model on disk.
- The [training unit](../api/training/) lists the trainer, its history, and its options.
