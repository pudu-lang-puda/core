---
title: "Fine-tuning with low-rank adapters"
description: "Train a rank-two adapter on a frozen weight matrix, count the trained parameters, watch the loss fall, and merge the adapter into the weight without changing the answers."
level: "advanced"
---

# Fine-tuning with low-rank adapters

Fine-tuning changes a trained model for a new task. Changing every weight costs memory for the gradients and the optimizer state, and it risks losing what the model already knows. A low-rank adapter freezes the original weight and learns only a small correction. The correction is a product of two thin matrices, so the number of trained parameters is small. This tutorial trains an adapter to reach a target, counts its parameters, and merges it back. The adapters are in the [parameter-efficient unit](../api/peft/).

## The mathematics

A frozen weight `W` maps an input row `x` to `x W`. An adapter adds a correction built from two matrices `A` and `B`, with a small rank `r`:

```text
y = x W + (alpha / r) x A B
```

The shapes are `A` of size `in` by `r`, and `B` of size `r` by `out`. The correction has rank at most `r`, whatever the size of `W`. Only `A` and `B` are trained, so the trained count is `r (in + out)`, not `in * out`.

The matrix `B` starts at zero, so the adapter at the start changes nothing. The scale `alpha / r` sets the size of the correction for a given rank. Merging writes the correction into the weight once, as `W + (alpha / r) A B`. After a merge the model needs no extra product, and it gives the same answers.

If the target change to `W` has rank one, a rank-one adapter can match it exactly. A rank-two adapter can match any rank-one change too, which is the reason a rank larger than the true change is enough.

## The program

The program draws a frozen sixteen by sixteen weight and a target that equals the weight plus a rank-one change `u v^T`. It attaches a rank-two adapter with `alpha` equal to `2`, so the scale is one. It trains the adapter with Adam at rate `0.02` for one hundred and twenty steps, prints the loss every thirty steps, and then merges the adapter and checks the answers.

```pudu
module LowRank

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.State.Store as Stores
import Kit.Peft.Adapters.Lora as Lora
import Kit.Peft.Adapters.Trainer as Trainer
import Kit.Peft.Config.Lora {LoraConfig, PerRank}
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Decomp as Decomp
import Kit.Tensor.Ops.Elementwise as Elementwise
import Kit.Tensor.Ops.Linalg as Linalg
import Kit.Tensor.Ops.Reduce as Reduce
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

const ROWS: Int = 32
const WIDTH: Int = 16

fn run() -> Result[Int, KitError] {
  // A frozen weight W, and inputs whose targets come from W plus a change of rank one.
  let (s1, weight) = Create.normal(&Streams.seeded(1), &[WIDTH, WIDTH], 0.0, 0.3, Float64)?
  let (s2, u) = Create.normal(&s1, &[WIDTH], 0.0, 0.5, Float64)?
  let (s3, v) = Create.normal(&s2, &[WIDTH], 0.0, 0.5, Float64)?
  let (_, x) = Create.normal(&s3, &[ROWS, WIDTH], 0.0, 1.0, Float64)?
  let target = Linalg.matmul(&x, &Elementwise.binary(Elementwise.Add, &weight, &Decomp.outer(&u, &v)?)?)?

  // An adapter of rank two on every parameter whose name ends in "weight".
  let base = Stores.insert(&Stores.empty(), "layer.weight", weight)?
  let (frozen, bundle) = Lora.attach(&base, LoraConfig{rank: 2, alpha: 2.0, rule: PerRank, targetSuffixes: ["weight"], freezeBase: true, seed: 3})?
  let stats = Lora.parameterStats(&frozen, &bundle)

  Io.writeLine("all parameters " + stats.totalParams.toText() + "  trained " + stats.trainableParams.toText())

  var adapter = bundle.adapters[0]
  var state = Trainer.initialAdamState(&adapter)?

  for step in 0..121 {
    // L = mean (y - t)^2, so dL/dy = 2 (y - t) / n.
    let difference = Elementwise.binary(Elementwise.Subtract, &Lora.forwardLora(&x, &weight, &adapter)?, &target)?

    if step % 30 == 0 {
      let squares = Elementwise.unary(Elementwise.Square, &difference)?

      Io.writeLine("step " + step.toText() + "  loss " + digits(Tensors.item(&Reduce.all(Reduce.Mean, &squares)?)?))
    }

    let slope = Elementwise.withScalar(Elementwise.Multiply, &difference, 2.0 / F.fromInt(ROWS * WIDTH))?
    let (gradient, _) = Trainer.loraLinearGrad(&x, &slope, &adapter)?
    let (updated, advanced) = Trainer.loraAdamWStep(&adapter, &gradient, &state, 0.02, 0.9, 0.999, 1e-8, 0.0, 10.0)?

    adapter = updated
    state = advanced
  }

  // Merging folds the adapter into the weight: the same answers with no extra work.
  let merged = Linalg.matmul(&x, &Lora.merge(&weight, &adapter)?)?
  let gap = Elementwise.binary(Elementwise.Subtract, &merged, &Lora.forwardLora(&x, &weight, &adapter)?)?

  Io.writeLine("merged weight gives the same answers: " + (Decomp.norm(&gap, Decomp.Inf)? < 1e-10).toText())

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
all parameters 320  trained 64
step 0  loss 0.6419
step 30  loss 0.0307
step 60  loss 0.0019
step 90  loss 0.0001
step 120  loss 0.0000
merged weight gives the same answers: true
```

## What the output shows

The first line counts the parameters. The model has `320` in total: the frozen weight holds `16 * 16 = 256`, and the adapter holds `A` with `16 * 2 = 32` values and `B` with `2 * 16 = 32` values. The trained count is `64`, which is the adapter alone. The base weight is frozen, so it takes no part in the gradient.

The loss falls from `0.6419` at step zero to `0.0307` at step thirty, `0.0019` at step sixty, `0.0001` at step ninety, and `0.0000` at step one hundred and twenty. The target has rank one, and the rank-two adapter is able to match it, so the loss approaches zero.

The last line is `true`. The merged weight `W + (alpha / r) A B` gives the same outputs as the frozen weight plus the adapter, to within `1e-10` in the infinity norm. The merge is therefore exact to that tolerance for this model. After merging, the layer is a single matrix product again, and the adapter is no longer needed.

## Use it in your project

Attach an adapter with `Lora.attach`, which takes the base parameters and a `LoraConfig` record. The record holds the rank, the scaling rule, the parameter name suffixes to adapt, the choice to freeze the base, and a seed. The function returns the frozen store and a bundle of adapters. Count the parameters with `Lora.parameterStats`. Train with the adapter's gradient and step functions, as the program does.

Use `Lora.merge` to fold an adapter into the weight for deployment, and `Lora.unmerge` to recover the frozen weight. Save only the adapter with `Lora.saveAdapter` when the base model is kept elsewhere.

## Exercises

1. Predict the trained count for a weight of size `64` by `32` with rank four. Use `r (in + out)`, then check it against the parameter count of your own copy of the program.
2. Predict the scale `alpha / r` if `alpha` were `8` and the rank were `4`. Explain whether the adapter's correction then grows or shrinks, compared with the program.
3. The output shows the loss at step zero as `0.6419`. Explain why the loss at step zero depends only on the target and the frozen weight, and not on the adapter's training.

## Where to go next

- [Saving and loading weights](saving-models.md) explains how the merged or adapter weights are stored.
- [Quantized weights](quantization.md) stores a frozen weight in fewer bits.
- [Optimizers and schedules](optimizers.md) explains the Adam rule that trains the adapter.
- [Training over replicas](replicas.md) splits a batch over several copies of a model.
- The [parameter-efficient unit](../api/peft/) lists the adapters, the configuration, and the merge functions.
