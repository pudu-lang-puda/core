---
title: "Datasets and batches"
description: "Hold samples in a dataset, split it into training and held-out parts, cut the training part into batches, and shuffle it differently in each epoch while keeping every run repeatable."
level: "intermediate"
---

# Datasets and batches

Training does not see a whole dataset at once. It sees batches, small groups of samples, and it sees each sample once per pass over the data, which is called an epoch. The loader in [Kit.Data](../api/data/) builds the batches. Its rules are simple to state and easy to get wrong, so this tutorial shows them on a small dataset with output you can check by hand.

## The mathematics

A dataset has `N` samples, each a pair of features and a label. A split with fraction `f` puts the share `f` of the samples in the training part and the rest in the held-out part. With ten samples and `f = 0.8`, that is eight and two. The held-out part is never used to update weights.

A batch size `B` cuts the training part into groups of `B` samples. With `M` training samples there are `ceil(M / B)` batches per epoch. The last batch holds `M - B * floor(M / B)` samples, which is smaller than `B` when `B` does not divide `M`. The loader can drop that last batch, and the flag `dropLast` controls it.

A shuffle reorders the samples before the cut. The order is a permutation drawn from a seeded stream. Two rules follow. The order is the same for the same seed and epoch, so a run is repeatable. The order differs from one epoch to the next, so the model does not see the samples in the same order every time.

## The program

The dataset has ten samples. Sample `i` has features `(i, i squared)` and label `i`. The program splits it with fraction `0.8`, so eight samples train and two are held out. It then builds batches of three, shuffled with seed `5`, and prints the labels of the batches for epoch zero and epoch one. It also checks that epoch zero gives the same batches when it is asked again.

```pudu
module Batches

import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Data.Loader.Dataset {Batch, Sample}
import Kit.Data.Loader.Dataset as Datasets
import Kit.Data.Schemas.Loader {LoaderConfig}
import Kit.Tensor.Storage.Tensor as Tensors

/// Ten samples: the features (i, i^2), and the label i.
fn samples() -> Result[Array[Sample], KitError] {
  var found: Array[Sample] = []

  for i in 0..10 {
    let x = F.fromInt(i)

    found = found.push(Sample{features: Tensors.fromValues(&[x, x * x], &[2], Float64)?, label: Tensors.fromValues(&[x], &[1], Float64)?})
  }

  Ok(found)
}

fn labels(batches: &Array[Batch]) -> Str { batches.map(|batch: Batch| Tensors.values(&batch.labels)).toText() }

fn run() -> Result[Int, KitError] {
  let dataset = Datasets.fromSamples(samples()?)

  // Eight samples to train on, two held out.
  let (training, held) = Datasets.split(&dataset, 0.8, 11)?

  Io.writeLine("training " + Datasets.length(&training).toText() + "  held out " + Datasets.length(&held).toText())

  let config = LoaderConfig{batchSize: 3, shuffle: true, dropLast: false, seed: 5}
  let first = Datasets.batchesForEpoch(&training, config, 0)?
  let second = Datasets.batchesForEpoch(&training, config, 1)?

  Io.writeLine("features of a batch: " + Tensors.describe(&first[0].features))
  Io.writeLine("epoch 0 labels " + labels(&first))
  Io.writeLine("epoch 1 labels " + labels(&second))
  Io.writeLine("epoch 0 again is the same: " + (labels(&first) == labels(&Datasets.batchesForEpoch(&training, config, 0)?)).toText())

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
training 8  held out 2
features of a batch: float64[3, 2] on cpu:0
epoch 0 labels [[5.0, 4.0, 9.0], [8.0, 1.0, 6.0], [0.0, 7.0]]
epoch 1 labels [[6.0, 4.0, 8.0], [5.0, 1.0, 0.0], [7.0, 9.0]]
epoch 0 again is the same: true
```

## What the output shows

The first line gives the sizes. Eight samples train and two are held out. The features of the first batch are described as `float64[3, 2]`: one row for each of its three samples, and one column for each of the two features.

Each epoch prints three batches, with three, three, and two labels. The batches cover the eight training samples exactly once. Epoch zero's labels are `5, 4, 9`, then `8, 1, 6`, then `0, 7`. Epoch one's labels are `6, 4, 8`, then `5, 1, 0`, then `7, 9`. The orders differ, and the same eight numbers appear in both. The held-out labels do not appear in either epoch.

The last line is `true`. Asking for epoch zero again with the same configuration gives the same batches. The shuffle is a function of the seed and the epoch, not of the time or of how many times the loader has been called.

## Use it in your project

Build a dataset from samples with `Datasets.fromSamples`. Split it with `Datasets.split`, which takes the fraction and a seed. Describe the batching with a `LoaderConfig` record holding the batch size, the shuffle flag, the drop-last flag, and the seed. Then call `Datasets.batchesForEpoch` with the epoch number for each pass, or `Datasets.batches` when one pass is enough. Keep the seed fixed while you debug a model, so that a change in the result has one cause.

Set `dropLast` to true when the model needs every batch to have the same size, for example when a fixed batch size is part of the design. Leave it false otherwise, so that no sample is skipped in an epoch.

## Exercises

1. The program uses ten samples, a split of `0.8`, and batches of three. Predict the number of batches per epoch and the size of the last one. Check against the output.
2. Set `dropLast` to true in your copy of the program. Predict how many samples each epoch then uses. The answer is six, so two samples are left out of each epoch. Say which batch they come from.
3. The shuffle uses a seed. Predict whether changing the seed from `5` to `6` changes the batches for epoch zero, and explain how you would test the answer.

## Where to go next

- [Random numbers](random-numbers.md) explains the seeded streams that the shuffle draws from.
- [The training loop](trainer.md) feeds these batches to a model with validation and a schedule.
- [Classification](classification.md) uses a split to hold out a sample for evaluation.
- [Optimizers and schedules](optimizers.md) explains how each batch changes the weights.
- The [data unit](../api/data/) lists every loader setting and dataset operation.
