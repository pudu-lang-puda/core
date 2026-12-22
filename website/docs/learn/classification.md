---
title: "Classification"
description: "Train a softmax regression with the cross-entropy loss, evaluate it on a fresh sample, and read its confusion table, accuracy, and macro F1."
level: "intermediate"
---

# Classification

A classifier assigns each input to one of a fixed set of classes. A softmax regression does this with one linear score per class. The scores are turned into probabilities, and the loss rewards the probability given to the true class. This tutorial trains such a model on three clusters of points, then measures it on points it has not seen. The layers and losses are in the [neural network unit](../api/nn/), and the metrics are in the [training unit](../api/training/).

## The mathematics

Let an input be a row `x` with two features, and let the model produce one score `z_k` for each of `K` classes, computed as a linear function of `x`. The softmax turns the scores into probabilities:

```text
p_k = exp(z_k) / (exp(z_1) + ... + exp(z_K))
```

If the true class of the input is `y`, the cross-entropy loss of one example is `-log p_y`. For `n` examples the loss is the mean:

```text
L = -(1/n) * sum over i of log p_{y_i}
```

The loss is small when the model gives the true class a probability near one. It is large when the model gives the true class a small probability. Training lowers `L` by gradient descent on the weights of the linear scores.

Evaluation uses a second sample that played no part in training. From the predicted and true classes, a confusion table counts how often each true class was given each predicted class. Accuracy is the share of examples on the diagonal. The F1 score of a class combines precision and recall for that class. The macro average gives every class the same weight.

## The program

The program draws forty points around each of three centres, with unit variance. It trains a linear model for one hundred and one steps with plain gradient descent, prints the loss every twenty-five steps, and then classifies a new sample of one hundred and twenty points.

```pudu
module Classifier

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Std.Option as Option
import Kit.Autograd.Engine.Backward as Backward
import Kit.Autograd.Graph.Tape as Tape
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Losses.Classification as Classification
import Kit.Nn.Modules.Module {Module}
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store {Store}
import Kit.Nn.State.Store as Stores
import Kit.Optim.Engine.Optimizers as Optimizers
import Kit.Optim.Groups.Parameters as Parameters
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Ops.Reduce as Reduce
import Kit.Tensor.Storage.Tensor {Tensor}
import Kit.Tensor.Storage.Tensor as Tensors
import Kit.Training.Metrics.Classification as Metrics

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

const CLASSES: Int = 3
const PER_CLASS: Int = 40

/// The centre of each class in the plane.
const CENTRES: Array[(Float64, Float64)] = [(0.0, 2.0), (-2.0, -1.0), (2.0, -1.0)]

/// Points around each centre with unit variance, and the class of each point.
fn sample(seed: Int) -> Result[(Tensor, Tensor), KitError] {
  var stream = Streams.seeded(seed)
  var points: Array[Float64] = []
  var labels: Array[Float64] = []

  for class in 0..CLASSES {
    let (cx, cy) = CENTRES[class]

    for _ in 0..PER_CLASS {
      let (afterX, dx) = Streams.normal(&stream)
      let (afterY, dy) = Streams.normal(&afterX)

      stream = afterY
      points = points.push(cx + dx).push(cy + dy)
      labels = labels.push(F.fromInt(class))
    }
  }

  Ok((Tensors.fromValues(&points, &[CLASSES * PER_CLASS, 2], Float64)?, Tensors.fromValues(&labels, &[CLASSES * PER_CLASS], Float64)?))
}

/// The scores of a model for every row of x.
fn scores(model: &Module, parameters: &Store, x: &Tensor) -> Result[Tensor, KitError] {
  let (t0, bound) = Stores.bind(&Tape.empty(), parameters)
  let (t1, input) = Tape.constant(&t0, *x)
  let (_, output) = Modules.evaluate(model, &t1, &bound, &input)?

  Ok(output.value)
}

fn run() -> Result[Int, KitError] {
  let (x, y) = sample(1)?
  let (_, model) = Linear.create(&Streams.seeded(0), "linear", 2, CLASSES, true, Float64)?
  let optimizer = Optimizers.create(Optimizers.Sgd, Parameters.Hyper{..Parameters.DEFAULT, learningRate: 0.5}, &[])?

  var parameters = Modules.assemble(&model)
  var state = Optimizers.emptyState()

  for epoch in 0..101 {
    let (t0, bound) = Stores.bind(&Tape.empty(), &parameters)
    let (t1, input) = Tape.constant(&t0, x)
    let (t2, target) = Tape.constant(&t1, y)
    let (pass, logits) = Modules.run(&model, &Modules.begin(&t2, &bound, Modules.TRAINING, Streams.seeded(0)), &input)?

    // L = -(1/n) sum_i log softmax(z_i)[y_i]
    let (t3, loss) = Classification.crossEntropyIndices(&pass.tape, &logits, &target)?
    let (_, gradients) = Backward.backward(&t3, &loss)?
    let (updated, advanced) = Optimizers.apply(&optimizer, &parameters, &Stores.gradientsOf(&gradients, &bound, &parameters)?, &state)?

    if epoch % 25 == 0 { Io.writeLine("epoch " + epoch.toText() + "  loss " + digits(Tensors.item(&loss.value)?)) }

    parameters = updated
    state = advanced
  }

  // A fresh sample the model has not seen.
  let (unseen, truth) = sample(2)?
  let predicted = Reduce.argmax(&scores(&model, &parameters, &unseen)?, 1, false)?
  let classes = |held: &Tensor| Tensors.values(held).map(|value: Float64| Option.unwrapOr(F.toInt(value), 0))
  let table = Metrics.observe(&Metrics.empty(CLASSES)?, &classes(&predicted), &classes(&truth))?
  let summary = Metrics.summarize(&table, Metrics.Macro)?

  Io.writeLine("accuracy  " + digits(summary.accuracy))
  Io.writeLine("macro f1  " + digits(summary.f1))
  Io.writeLine("confusion " + table.counts.toText())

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
epoch 0  loss 1.4812
epoch 25  loss 0.1939
epoch 50  loss 0.1722
epoch 75  loss 0.1619
epoch 100  loss 0.1555
accuracy  0.9833
macro f1  0.9833
confusion [39, 0, 1, 1, 39, 0, 0, 0, 40]
```

## What the output shows

The loss falls from `1.4812` at step zero to `0.1555` at step one hundred. Most of the fall happens in the first twenty-five steps. The curve flattens because the clusters overlap a little, and the loss cannot reach zero.

The evaluation sample has three classes of forty points each. The confusion table is printed as a flat list of nine counts. The program stores the table with the true class as the row, so the first three entries are the row for true class zero: `39` examples were predicted as class zero, `0` as class one, and `1` as class two. The second row, for class one, has `1`, `39`, and `0`. The third row, for class two, has `0`, `0`, and `40`. The source of the table confirms this order: each observation adds one to the count at the true class times the number of classes plus the predicted class.

Accuracy is `0.9833`, which is `118` correct out of `120`. The macro F1 is also `0.9833`. In this sample the classes are the same size and the errors are few, so the two numbers agree. In a sample with unequal classes they can differ, and the macro average is the one that counts a rare class as much as a common one.

## Use it in your project

Build the model with `Linear.create`, one layer with as many outputs as classes. Compute the loss with `Classification.crossEntropyIndices`, which takes the logits and the integer labels. For evaluation, keep the held-out sample apart from training, and call `Metrics.observe` on the predicted and true classes. `Metrics.summarize` then returns accuracy, precision, recall, and F1, with a choice of average. Read the confusion table row by row, as described above, before you trust a single number.

When you report a result, give the sample size with it. An accuracy of `0.9833` on one hundred and twenty examples is a different claim from the same accuracy on twelve thousand.

## Exercises

1. Suppose the diagonal entry for class two were `39` instead of `40`, with the total still `120`. Predict the accuracy from the formula for accuracy, then compare with the printed value of `0.9833`.
2. Predict what the loss would be if the model gave every class the probability one third for every example. Use the formula for `-log p_y`, then explain why a trained model should do better than this value.
3. Using the table, count how many examples of class one were predicted correctly, and state the recall of class one.

## Where to go next

- [A first neural network](networks.md) trains a model with a hidden layer and a regression loss.
- [Datasets and batches](data.md) explains how the training sample is split and batched.
- [Choosing a model by cross-validation](model-selection.md) shows how to compare models on held-out data.
- The [training unit](../api/training/) lists the metrics and the trainer.
- The [classical unit](../api/classical/) has classifiers that are fitted to a table.
