---
title: "Choosing a model by cross-validation"
description: "Compare ridge regression models with different penalties by five-fold cross-validation, choose the penalty by held-out error alone, and check the choice on a sample the search never saw."
level: "intermediate"
---

# Choosing a model by cross-validation

A model with many features can fit its training sample almost exactly and still predict poorly. A penalty on the size of the weights limits this. Choosing the penalty is a model selection problem, and the choice must be made without the sample that will judge the final model. Cross-validation does this by splitting the training sample into folds, training on all but one fold, and testing on the fold left out. This tutorial applies it to ridge regression, with the classical tools in the [classical unit](../api/classical/).

## The mathematics

Ridge regression chooses weights `w` that minimize

```text
||y - X w||^2 + penalty * ||w||^2
```

With a penalty of zero this is ordinary least squares. A larger penalty shrinks the weights toward zero. This makes the fit less sensitive to noise, at the cost of bias. A penalty that is too large underfits, and one that is too small overfits.

In five-fold cross-validation the `n` rows are split into five folds of about `n / 5` rows each. For each candidate penalty, the model is trained five times, each time on four folds, and its mean squared error is measured on the fold left out. The score of a penalty is the mean of the five errors. The chosen penalty is the one with the smallest score.

The chosen penalty is then judged on a separate sample. That sample took no part in any fold, so its error is an honest estimate of the error on new data.

## The program

The data are thirty noisy samples of `sin(2x)` on the interval from `-1` to `1`. Each input is expanded into the powers `x` through `x^9`, which gives nine features. The program splits the rows into five folds, scores six penalties, prints the scores, and chooses the best. It then trains a model with the chosen penalty, and two others, on the training sample and measures each on a fresh sample.

```pudu
module ModelSelection

import Std.Fmt as Fmt
import Std.Io as Io
import Std.Math.Float as F
import Kit.Classical.Data.Table {Table}
import Kit.Classical.Data.Table as Tables
import Kit.Classical.Linear.LeastSquares as LeastSquares
import Kit.Classical.Selection.Folds as Folds
import Kit.Classical.Selection.Search as Search
import Kit.Core.Errors.Error {KitError}
import Kit.Random.Sources.Stream as Streams
import Kit.Training.Metrics.Residuals as Residuals

/// A number with four decimals.
fn digits(value: Float64) -> Str { Fmt.sprintf("%.4f", &[value.toText()]) }

const ROWS: Int = 30
const DEGREE: Int = 9

/// Noisy samples of sin(2x) on [-1, 1], with the powers x, x^2, ..., x^9 as features.
fn sample(seed: Int) -> Result[Table, KitError] {
  var stream = Streams.seeded(seed)
  var rows: Array[Array[Float64]] = []
  var targets: Array[Float64] = []

  for _ in 0..ROWS {
    let (afterX, x) = Streams.between(&stream, -1.0, 1.0)
    let (afterNoise, noise) = Streams.normal(&afterX)
    var powers: Array[Float64] = []
    var power = 1.0

    for _ in 0..DEGREE {
      power = power * x
      powers = powers.push(power)
    }

    stream = afterNoise
    rows = rows.push(powers)
    targets = targets.push(F.sin(2.0 * x) + 0.2 * noise)
  }

  Tables.table(Tables.tensorOf(&rows)?, targets)
}

/// Fits ridge regression with the given penalty, and returns its predictor.
fn ridge(penalty: Float64) -> Search.Trainer {
  |table: Table| {
    let model = LeastSquares.fitLinear(&table, penalty)?

    Ok(|features| LeastSquares.predictLinear(&model, &features))
  }
}

fn meanSquared(predicted: Array[Float64], actual: Array[Float64]) -> Result[Float64, KitError] { Ok(Residuals.meanSquared(&Residuals.observe(&Residuals.EMPTY, &predicted, &actual)?)) }

fn run() -> Result[Int, KitError] {
  let table = sample(3)?
  let penalties = [0.0, 0.001, 0.01, 0.1, 1.0, 10.0]
  let folds = Folds.folds(&Streams.seeded(5), ROWS, 5)?

  // The mean error on the held-out fold, over five folds, for each penalty.
  let search = Search.searchGrid(&table, &folds, &penalties, ridge, meanSquared, Search.Lower)?

  for at in 0..penalties.length() { Io.writeLine("penalty " + penalties[at].toText() + "  error " + digits(search.scores[at])) }

  Io.writeLine("chosen  " + search.best.toText())

  // A test sample that took no part in the choice.
  let unseen = sample(4)?

  for penalty in [0.0, search.best, 10.0] {
    let predict = ridge(penalty)(table)?

    Io.writeLine("penalty " + penalty.toText() + "  test error " + digits(meanSquared(predict(unseen.features)?, unseen.targets)?))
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
penalty 0.0  error 0.0571
penalty 1.0e-3  error 0.0407
penalty 1.0e-2  error 0.0390
penalty 0.1  error 0.0388
penalty 1.0  error 0.0706
penalty 10.0  error 0.2438
chosen  0.1
penalty 0.0  test error 0.0442
penalty 0.1  test error 0.0408
penalty 10.0  test error 0.1361
```

## What the output shows

The scores fall, then rise. With no penalty the mean held-out error is `0.0571`. At penalty `0.001` it is `0.0407`, at `0.01` it is `0.0390`, and at `0.1` it is `0.0388`, the smallest. At `1.0` it rises to `0.0706`, and at `10.0` it is `0.2438`, which underfits badly. The program chooses `0.1`.

The choice used only the held-out errors of the five folds. The test sample was generated later, with another seed, and it was not used in the search. On that sample the penalty of zero gives an error of `0.0442`, the chosen penalty gives `0.0408`, and the penalty of `10.0` gives `0.1361`. The chosen model is the best of the three on the test sample as well, but a single comparison of three numbers is not a proof, and the test sample should be reported once, at the end.

The gap between the mean fold error and the test error for the chosen penalty is small here. That is the situation cross-validation aims for. A large gap would suggest the folds do not represent the data.

## Use it in your project

Create folds with `Folds.folds`, passing a seeded stream, the number of rows, and the number of folds. Score each candidate with `Search.searchGrid`, which takes the table, the folds, the candidate values, a function that trains a predictor, a function that measures error, and whether lower is better. The ridge trainer here is built with `LeastSquares.fitLinear` and `LeastSquares.predictLinear`. Choose the candidate with `search.best`, and measure the final model on a sample held back from the whole search.

Keep the candidate values on a logarithmic scale when they span several orders of magnitude, as the program does. Report the scores of all candidates, not only the best, so the reader can see whether the minimum is sharp or flat.

## Exercises

1. The program uses thirty rows and five folds. Predict how many rows are in each fold and how many rows each training run uses. Check against the fold sizes in your own run.
2. The score at penalty `0.1` is `0.0388` and at `1.0` it is `0.0706`. Say which penalty a search over `1.0` and `10.0` alone would choose, and explain why its model would be worse than the one the program chooses.
3. Explain why the test sample must not be used to choose the penalty, using the description of the held-out error in the mathematics section.

## Where to go next

- [Linear systems and least squares](linear-systems.md) explains the unpenalized fit that ridge regression extends.
- [Classification](classification.md) uses a held-out sample to judge a classifier.
- [Datasets and batches](data.md) explains splits of a sample for neural network training.
- [Saving and loading weights](saving-models.md) stores the chosen model.
- The [classical unit](../api/classical/) lists the search, the folds, and the linear models.
