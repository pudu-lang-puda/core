---
title: "Random numbers"
description: "Treat a random stream as a value, reproduce a sample from its seed, fork independent streams, and estimate pi by Monte Carlo with a stated standard error."
level: "basic"
---

# Random numbers

Many numerical methods draw random numbers. Initial weights, shuffled batches, and simulated data all need them. This package treats a random source as a value. Drawing a number returns the number and a new source, and the old source is unchanged. Nothing is hidden in global state, so a run can be repeated exactly. The [random unit](../api/random/) describes the sources. This tutorial shows the rules they follow and uses them to estimate pi.

## The mathematics

A point `(x, y)` is drawn uniformly from the unit square, with `x` and `y` each between zero and one. The quarter circle of radius one covers the area `pi / 4`. So the probability that a point falls inside the circle is

```text
p = pi / 4
```

If `n` points are drawn and `k` fall inside, the estimate is `4 k / n`. The number `k` is a binomial count, so the standard error of the estimate is

```text
4 * sqrt(p (1 - p) / n)
```

With `p = pi / 4` and `n = 10000`, this is about `0.016`. The error does not fall in a straight line with `n`. It falls as one over the square root of `n`, so a hundred times more points give ten times less error.

A sample mean has its own standard error. For `n` draws from a distribution with standard deviation `sigma`, the standard error of the mean is `sigma / sqrt(n)`.

## The program

The program seeds one stream with `7`. It checks that the same seed gives the same first number, and that a fork of the stream gives a different one. It then estimates pi with three sample sizes, and draws ten thousand values from a normal distribution with mean `3` and standard deviation `2`.

```pudu
module MonteCarloPi

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Core.Errors.Error {KitError}
import Kit.Core.Types.DType {Float64}
import Kit.Random.Sources.Stream {Stream}
import Kit.Random.Sources.Stream as Streams
import Kit.Tensor.Construct.Create as Create
import Kit.Tensor.Ops.Stats as Stats

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

/// The share of `count` uniform points of the unit square that fall inside the quarter circle, times four.
fn estimate(stream: &Stream, count: Int) -> Float64 {
  var current = *stream
  var inside = 0

  for _ in 0..count {
    let (afterX, x) = Streams.uniform(&current)
    let (afterY, y) = Streams.uniform(&afterX)

    current = afterY

    if x * x + y * y < 1.0 { inside = inside + 1 }
  }

  4.0 * F.fromInt(inside) / F.fromInt(count)
}

fn run() -> Result[Int, KitError] {
  let root = Streams.seeded(7)

  // The same seed draws the same numbers; a fork draws others.
  let (_, first) = Streams.uniform(&root)
  let (_, again) = Streams.uniform(&Streams.seeded(7))
  let (_, other) = Streams.uniform(&Streams.fork(&root, 1))

  Io.writeLine("same seed, same number:  " + (first == again).toText())
  Io.writeLine("fork, same number:       " + (first == other).toText())

  // The error of the estimate falls as one over the square root of the count.
  for count in [100, 10000, 100000] { Io.writeLine("pi from " + count.toText() + " points: " + estimate(&root, count).toText()) }

  // Ten thousand draws of N(3, 2^2).
  let (_, sample) = Create.normal(&root, &[10000], 3.0, 2.0, Float64)?

  Io.writeLine("mean " + digits(Stats.mean(&sample)?))
  Io.writeLine("standard deviation " + digits(Stats.std(&sample, true)?))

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
same seed, same number:  true
fork, same number:       false
pi from 100 points: 2.96
pi from 10000 points: 3.158
pi from 100000 points: 3.1412
mean 2.9616
standard deviation 1.9866
```

## What the output shows

The first two lines are the rules in action. Two streams with the same seed give the same number, so the first line says `true`. The fork gives a different number, so the second line says `false`. Drawing does not change `root`. The function `estimate` therefore keeps the stream that each draw returns and draws the next number from that one.

The three estimates of pi are `2.96`, `3.158`, and `3.1412`. The error of the first is large, as expected for a hundred points, where the standard error is about `0.16`. The error of the last is small. The middle estimate is about one standard error from the true value, which is a usual outcome.

The sample of ten thousand normal draws has mean `2.9616`. Its standard error is `2 / 100 = 0.02`. The distance from three is about `0.038`, which is within two standard errors. The printed standard deviation, `1.9866`, is close to the true value of two for the same reason.

## Use it in your project

Create a stream with `Streams.seeded` and a seed of your choice. Draw from it with `Streams.uniform` and `Streams.normal`, each of which returns a pair: the next stream, then the value. Draw the following number from the stream that came back, because the old one gives the same number again. To give parallel work its own independent stream, use `Streams.fork` with a distinct index, as the program does. Tensors of random values come from `Kit.Tensor.Construct.Create`, whose `normal` takes a stream and a shape. The same stream always gives the same tensor.

When you report an estimate, report its standard error too. A number such as `3.158` means little without the `0.016` beside it.

## Exercises

1. Run the estimate with a sample of one thousand points. Using the formula, predict its standard error before you run it, then compare with the output of a second run with a different seed.
2. Change the seed of the root stream and predict whether the three estimates of pi change. Explain why the rule that the same seed gives the same value makes the change predictable.
3. How many points give a standard error of `0.001` for the estimate of pi? Use the formula. The answer is about 2.7 million, so the error falls slowly.

## Where to go next

- [Reductions and statistics](statistics.md) uses the sample means and standard deviations from this tutorial.
- [Datasets and batches](data.md) shuffles data with a seeded stream.
- The [neural network unit](../api/nn/) draws the initial weights of its layers from the same kind of stream.
- The [random unit](../api/random/) lists every source and distribution.
- The [tensor unit](../api/tensor/) shows how sampled values become tensors.
