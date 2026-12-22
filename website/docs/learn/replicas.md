---
title: "Training over replicas"
description: "Cut a batch into parts, compute each part's gradient on its own replica, and average the gradients by the size of each part, so that the result matches one process over the whole batch."
level: "advanced"
---

# Training over replicas

A replica is a copy of a model that computes gradients on part of a batch. The question is whether splitting the batch changes the answer. It does not, if the gradients are combined correctly. This tutorial shows the rule for combining them, and checks that one replica, two replicas, and four replicas give the same loss and the same gradients. The distributed layer is in the [distributed unit](../api/distributed/).

## The mathematics

Take a batch of `N` rows, and a loss that is the mean over the rows: `L = (1/N) sum of l_i`. Split the rows into parts of sizes `n_1, ..., n_p` with `n_1 + ... + n_p = N`. Let `L_k` be the mean loss over part `k`, and `g_k` its gradient. The gradient over the whole batch is

```text
g = sum over k of (n_k / N) g_k
```

The weight of each part is its share of the rows, not one over the number of parts. This matters when the parts are unequal. An average of the part means with equal weights would give a different answer whenever the parts differ in size. The same weights combine the losses: `L = sum over k of (n_k / N) L_k`.

A batch of ten rows split into four parts is cut into sizes that differ by at most one. The sizes are `3`, `3`, `2`, and `2`, and the shares are `0.3`, `0.3`, `0.2`, and `0.2`.

## The program

The program draws a batch of ten rows with three inputs and two targets, and a network of one hidden layer with a GELU activation. It prints the sizes of the four parts. Then it computes one step with one replica, and one step with each of two and four replicas. For each, it prints the loss and whether the gradients agree with the single replica to within `1e-12`.

```pudu
module ReplicaTraining

import Std.Fmt as Fmt
import Std.Io as Io
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Data.Loader.Dataset {Batch}
import Kit.Distributed.Parallel.Replicas as Replicas
import Kit.Distributed.Parallel.Replicas {Replication}
import Kit.Nn.Layers.Activation as Activation
import Kit.Nn.Layers.Linear as Linear
import Kit.Nn.Losses.Regression as Regression
import Kit.Nn.Modules.Compose as Compose
import Kit.Nn.Modules.Module as Modules
import Kit.Nn.State.Store {Store}
import Kit.Nn.State.Store as Stores
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Decomp as Decomp
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Training.Engine.Trainer {LossInput}

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// The largest difference between two sets of gradients.
fn apart(left: &Store, right: &Store) -> Result[Float64, KitError] {
  var most = 0.0

  for name in Stores.names(left) {
    let gap = Decomp.norm(&Elementwise.binary(Elementwise.Subtract, &Stores.get(left, name)?, &Stores.get(right, name)?)?, Decomp.Inf)?

    if gap > most { most = gap }
  }

  Ok(most)
}

fn run() -> Result[Int, KitError] {
  let (s1, x) = Create.normal(&Streams.seeded(0), &[10, 3], 0.0, 1.0, Float64)?
  let (s2, y) = Create.normal(&s1, &[10, 2], 0.0, 1.0, Float64)?
  let batch = Batch{features: x, labels: y, size: 10}

  let (s3, hidden) = Linear.create(&s2, "hidden", 3, 8, true, Float64)?
  let (_, output) = Linear.create(&s3, "output", 8, 2, true, Float64)?
  let model = Compose.sequential("network", &[hidden, Activation.gelu("gelu"), output])?
  let parameters = Modules.assemble(&model)
  let loss = |given: LossInput| Regression.mse(&given.tape, &given.prediction, &given.target)

  let sizes = Replicas.shard(&batch, 4)?.map(|part: Batch| part.size)

  Io.writeLine("ten rows over four replicas: " + sizes.toText())

  let alone = Replicas.step(&model, &parameters, &batch, loss, &Replication{replicas: 1, workers: 1, seed: 1})?

  for replicas in [1, 2, 4] {
    let step = Replicas.step(&model, &parameters, &batch, loss, &Replication{replicas: replicas, workers: replicas, seed: 1})?

    Io.writeLine(replicas.toText() + " replicas  loss " + digits(step.loss) + "  gradients agree: " + (apart(&alone.gradients, &step.gradients)? < 1e-12).toText())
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
ten rows over four replicas: [3, 3, 2, 2]
1 replicas  loss 0.9092  gradients agree: true
2 replicas  loss 0.9092  gradients agree: true
4 replicas  loss 0.9092  gradients agree: true
```

## What the output shows

The first line prints `[3, 3, 2, 2]`, the sizes of the four parts. The parts are as equal as the row count allows, and the largest part has one more row than the smallest.

The three lines after it all print a loss of `0.9092` and `gradients agree: true`. The loss is the same for one, two, and four replicas, because the shares combine the part losses into the batch loss. The gradients agree with the single replica to the tolerance, so the uneven parts of four replicas give the same update as the whole batch in one process.

The replicas run on a bounded number of threads, and that number does not change the answer. The workers here are threads of this program, which is the setting this tutorial runs.

## Use it in your project

Cut a batch with `Replicas.shard`, which returns the parts with their sizes. Run a step with `Replicas.step`, passing the model, its parameters, the batch, the loss, and a `Replication` record. The record holds the number of replicas, the number of workers, and a seed. The step returns the loss, the averaged gradients, and the store with averaged running statistics. It does not change the weights, so give the gradients to an optimizer. The number of workers only sets how many threads run at once, so it can be tuned without changing the result.

The loss must be a mean over the rows of the batch, as in the mathematics. The merge weights each part by its share, which gives the batch gradient only for a mean. Keep the agreement check in your tests when you change the loss.

## Exercises

1. Predict the sizes of the parts if the batch had eleven rows and there were four parts. Use the rule that the sizes differ by at most one.
2. Using the shares in the mathematics section, compute the batch loss if the four part losses were `1.0`, `1.0`, `0.5`, and `0.5`.
3. Explain why averaging the four part gradients with equal weights would give the wrong answer for the sizes `3`, `3`, `2`, and `2`, and state the weights that give the right one.

## Where to go next

- [Datasets and batches](data.md) explains how the batch that is sharded is built.
- [The training loop](trainer.md) runs many steps and records the history.
- [Fine-tuning with low-rank adapters](low-rank-adapters.md) trains a small part of a model.
- [Optimizers and schedules](optimizers.md) explains how the averaged gradient is used.
- The [distributed unit](../api/distributed/) lists the replication functions and their settings.
