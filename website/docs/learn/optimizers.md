---
title: "Optimizers and schedules"
description: "Compare gradient descent, momentum, and Adam on a quadratic with two curvatures, find the largest stable learning rate, and read a warmup and cosine schedule."
level: "intermediate"
---

# Optimizers and schedules

An optimizer turns a gradient into a change of the weights. The simplest rule, gradient descent, moves against the gradient by a step of size equal to the learning rate. Other rules keep a memory of past gradients or scale each weight separately. A schedule changes the learning rate over the course of training. This tutorial compares three optimizers on one function where the choice matters, and reads a schedule. The optimizers are in the [optimization unit](../api/optim/).

## The mathematics

Take the function

```text
f(x, y) = (x^2 + 50 y^2) / 2
```

Its gradient is `(x, 50 y)`. Along `x` the curvature is one, and along `y` it is fifty. Gradient descent with learning rate `r` multiplies each coordinate by a factor. The factor for `x` is `1 - r`. The factor for `y` is `1 - 50 r`. The steps converge only when every factor has absolute value below one, which needs `r < 2 / 50 = 0.04`.

Momentum keeps a running velocity `v` and moves by `v`, so consecutive gradients in the same direction add up. Adam keeps a running mean `m` of the gradient and a running mean `s` of its square, and moves each coordinate by `r m / (sqrt(s) + eps)`, with both means corrected for having started at zero. Each coordinate therefore takes steps of about the same size, whatever its gradient.

A warmup schedule raises the rate linearly from a small value over the first steps. A cosine schedule then lowers it along half a cosine wave, from its peak to a floor. For a warmup of `W` steps, a peak `a`, a total of `T` steps, and a floor `b`, the rate after the warmup is

```text
b + (a - b) * (1 + cos(pi * (t - W) / (T - W))) / 2
```

## The program

The program starts at `(10, 1)` and runs each optimizer on `f`. It reports the value of `f` after fifty and after two hundred steps. The first two rows use gradient descent at `0.02` and `0.041`, the third uses momentum at `0.02`, and the fourth uses Adam at `0.5`. The last line prints a warmup and cosine schedule at five steps.

```pudu
module OptimizerRace

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Nn.State.Store as Stores
import Kit.Optim.Engine.Optimizers {Adam, Algorithm, Momentum, Sgd}
import Kit.Optim.Engine.Optimizers as Optimizers
import Kit.Optim.Groups.Parameters as Parameters
import Kit.Optim.Schedule.Rates as Rates
import Kit.Tensor.Storage.Tensor as Tensors

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// f(x, y) = (x^2 + 50 y^2) / 2 after `steps` updates from (10, 1). Its gradient is (x, 50 y).
fn minimize(algorithm: Algorithm, rate: Float64, steps: Int) -> Result[Float64, KitError] {
  let optimizer = Optimizers.create(algorithm, Parameters.Hyper{..Parameters.DEFAULT, learningRate: rate}, &[])?

  var parameters = Stores.insert(&Stores.empty(), "point", Tensors.fromValues(&[10.0, 1.0], &[2], Float64)?)?
  var state = Optimizers.emptyState()

  for _ in 0..steps {
    let at = Tensors.values(&Stores.get(&parameters, "point")?)
    let gradient = Stores.insert(&Stores.empty(), "point", Tensors.fromValues(&[at[0], 50.0 * at[1]], &[2], Float64)?)?
    let (updated, advanced) = Optimizers.apply(&optimizer, &parameters, &gradient, &state)?

    parameters = updated
    state = advanced
  }

  let at = Tensors.values(&Stores.get(&parameters, "point")?)

  Ok((at[0] * at[0] + 50.0 * at[1] * at[1]) / 2.0)
}

fn run() -> Result[Int, KitError] {
  for (name, algorithm, rate) in [("sgd,      rate 0.02 ", Sgd, 0.02), ("sgd,      rate 0.041", Sgd, 0.041), ("momentum, rate 0.02 ", Momentum, 0.02), ("adam,     rate 0.5  ", Adam, 0.5)] {
    Io.writeLine(name + "  f after 50 steps " + digits(minimize(algorithm, rate, 50)?) + "  after 200 steps " + digits(minimize(algorithm, rate, 200)?))
  }

  // Ten steps of warmup, then a cosine down to the minimum.
  let plan = Rates.checked(Rates.warmupCosine(0.1, 10, 100, 0.001))?
  var rates: Array[Str] = []

  for step in [0, 5, 10, 55, 100] { rates = rates.push(digits(Rates.rate(&plan, step)?)) }

  Io.writeLine("rates at steps 0, 5, 10, 55, 100:  " + rates.join("  "))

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
sgd,      rate 0.02   f after 50 steps 6.6310  after 200 steps 0.0155
sgd,      rate 0.041  f after 50 steps 3288.2915  after 200 steps 7475833781.2212
momentum, rate 0.02   f after 50 steps 0.3350  after 200 steps 0.0000
adam,     rate 0.5    f after 50 steps 0.1467  after 200 steps 0.0000
rates at steps 0, 5, 10, 55, 100:  0.0100  0.0600  0.1000  0.0505  0.0010
```

## What the output shows

At rate `0.02`, gradient descent reaches `6.6310` after fifty steps and `0.0155` after two hundred. The factor for `y` is `1 - 50 * 0.02 = 0`, so `y` is zero after one step. The value of `f` is then `x^2 / 2`, and `x` shrinks by `0.98` per step. After fifty steps `x` is `10 * 0.98^50`, which is about `3.64`, and `3.64^2 / 2` is about `6.63`, as printed.

At rate `0.041` the factor for `y` is `1 - 2.05 = -1.05`, which has absolute value above one. The size of `y` grows by a factor of `1.05` per step, and `f` reaches `3288.2915` after fifty steps and `7475833781.2212` after two hundred. The step is one thousandth above the limit `0.04`, and the difference is enough to diverge.

Momentum at the same rate `0.02` converges, and reaches `0.0000` by two hundred steps. Adam at rate `0.5` also reaches `0.0000`. Adam's rate is not comparable with the others, because each coordinate moves by about the rate in every step.

The schedule line shows the rates at steps `0`, `5`, `10`, `55`, and `100`. They are `0.0100`, `0.0600`, `0.1000`, `0.0505`, and `0.0010`. The rate rises linearly to `0.1` at the end of the ten warmup steps. At step fifty-five, halfway through the cosine part, it is the mean of `0.1` and `0.001`, which is `0.0505`. At the last step it is the floor.

## Use it in your project

Create an optimizer with `Optimizers.create`, choosing the algorithm, the hyperparameters in a `Parameters.Hyper` record, and any parameter groups. The learning rate is set in that record. Build a schedule with `Rates.warmupCosine`, check it with `Rates.checked`, and read the rate for a step with `Rates.rate`. For a quadratic-like problem, estimate the curvature first, as the stability limit `2 / curvature` depends on it.

When a run diverges, lower the rate before you change anything else. A larger rate is not better in general: on this function gradient descent is stable only below `0.04`.

## Exercises

1. Using the limit `2 / 50`, predict whether gradient descent at rate `0.039` converges. Check the prediction by changing the rate in your copy of the program.
2. Predict the value of `x` after one step of gradient descent at rate `0.02` from `(10, 1)`. Use the factor `1 - rate` for `x`.
3. Using the schedule formula, compute the rate at step `10` for a warmup of ten steps and a peak of `0.1`. Explain why this equals the peak.

## Where to go next

- [A first neural network](networks.md) trains with Adam on a small problem.
- [The training loop](trainer.md) applies a schedule and gradient clipping to a whole run.
- [Second derivatives and Newton's method](second-order.md) uses curvature directly instead of a rate.
- [Datasets and batches](data.md) shows how a sample is cut into the batches that give each gradient.
- The [optimization unit](../api/optim/) lists every algorithm and schedule.
