---
type: test
path: "@root/test/Kit/ClassicalTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, classical, data, linear, trees, geometry, selection]
---

# ClassicalTest

Qualification suite for the classical unit: tables, scaling and encoding, linear and logistic models, trees, forests, boosting, neighbours, clusters, components, naive Bayes, folds, and search. The file holds one suite, `Classical`, with one test. The test passes when a `Rules` schema accepts the collected facts: no claim is broken, and every refusal in the list is made by name.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. Each reference value is written in the test as a plain number. A separate program computes it in exact fractions and fifty decimal digits. That program searches trees and clusters by trying every possibility.

A value matches when its difference from the reference is at most `1e-11 * (1 + |expected|)`. The weights of nearly dependent columns match within `1e-9` relative. Labels and classes are compared exactly, since they are discrete. Inertia and predicted values use the tolerance.

## Claims

One row for each `Claim` in `claims()`.

| Claim | Checks |
| ----- | ------ |
| least squares and ridge | `fitLinear` with penalty zero and with penalty `0.7` equals the reference weights and intercept |
| nearly dependent columns | `fitLinear` with penalty zero on columns that differ by `2^-20` equals the reference weights within `1e-9` |
| logistic regression | `fitLogistic` with penalty `0.5`, fifty steps, and tolerance `1e-12` equals the reference weights, and `predictLogistic` equals the probabilities cut at one half |
| trees | `fitTree` with depth three and leaf two on values, and depth two and leaf one on classes, with seed one, equals the reference answers, and the classes match exactly |
| boosting | Four rounds at rate `0.3` with depth two and leaf two equal the reference scores for squared loss and the reference probabilities for logistic loss |
| forests | Seven regression trees with `Some(2)` columns equal the mean of their trees. The same seed repeats the forest, another seed changes it, and the classification forest agrees with at least thirteen of fourteen training classes |
| neighbours | Regression means with `count` three and class shares with `count` four equal the reference. Equal distances keep the earlier row, and equal shares go to the lowest class |
| clusters | The best of twenty restarts on nine rows reaches the reference inertia. Labels equal `nearestCentres`. Identical rows give zero inertia |
| components | Two components give the reference variances and directions. Three components reconstruct the input after projection |
| naive Bayes | Class probabilities with smoothing `0.01` equal the reference. A row far from every class still gives probabilities that sum to one. Predictions equal the reference classes |
| scaling and one-hot columns | `Standard` and `MinMax` on new rows equal the reference. Inverse scaling restores the rows. A constant column maps to zero. One-hot columns equal the reference indicators |
| folds | Plain folds of fourteen rows into four cover every row once, with test sizes three or four. The same seed repeats the folds, and another seed changes them. Stratified folds keep the class counts within the reference bounds |
| search | A grid of three ridge penalties under `Lower` gives the reference scores and picks the reference candidate. Under `Higher` on the candidates zero, eight, and one, it picks eight. `combinations` equals the four reference lists |

## Refusals

`accepted()` runs each call below. Each call must be refused with the error kind shown, and its message must name the cause. A call that is not refused is listed as `accepted:` with its name.

| Call | Error kind |
| ---- | ---------- |
| `table` with one target for fourteen rows | `ShapeMismatch` |
| `table` with an undefined feature | `InvalidArgument` |
| `table` with an undefined target | `InvalidArgument` |
| `pick` with row fourteen of fourteen rows | `OutOfBounds` |
| `predictLinear` with another width | `ShapeMismatch` |
| `fitLinear` with a negative penalty | `InvalidArgument` |
| `fitLinear` with dependent columns and penalty zero | `UndefinedResult` |
| `fitLinear` with three rows and penalty zero | `UndefinedResult` |
| `fitLogistic` with classes a plane separates and penalty zero | `UndefinedResult` |
| `fitLogistic` with targets other than zero and one | `InvalidArgument` |
| `fitLogistic` with `steps` of zero | `InvalidArgument` |
| `fitTree` with `depth` of minus one | `InvalidArgument` |
| `fitTree` with `leaf` of zero | `InvalidArgument` |
| `fitTree` with `columns` of four over three columns | `InvalidArgument` |
| `fitForest` with `trees` of zero | `InvalidArgument` |
| `fitBoosting` with `rounds` of zero | `InvalidArgument` |
| `fitBoosting` with `rate` of zero | `InvalidArgument` |
| `fitBoosting` with targets other than zero and one under `LogisticLoss` | `InvalidArgument` |
| `predictNeighbours` with `count` of zero | `InvalidArgument` |
| `fitClusters` with `count` of fifteen over fourteen rows | `InvalidArgument` |
| `fitComponents` with `count` of four over three columns | `InvalidArgument` |
| `fitNaiveBayes` with a class that does not vary and zero smoothing | `UndefinedResult` |
| `applyOneHot` with a value not seen when fitting | `InvalidArgument` |
| `folds` with `count` of one | `InvalidArgument` |
| `stratifiedFolds` with a class of three rows and `count` of four | `InvalidArgument` |
| `searchGrid` with no candidates | `InvalidArgument` |
| `searchGrid` with a score that is not a number | `UndefinedResult` |

## Scope

- Tables are in [[src/Kit/Classical/Data/Table]].
- Scaling and encoding are in [[src/Kit/Classical/Prepare/Scaling]] and [[src/Kit/Classical/Prepare/OneHot]].
- Linear and logistic models are in [[src/Kit/Classical/Linear/LeastSquares]] and [[src/Kit/Classical/Linear/Logistic]].
- Trees, forests, and boosting are in [[src/Kit/Classical/Trees/Tree]], [[src/Kit/Classical/Trees/Forest]], and [[src/Kit/Classical/Trees/Boosting]].
- Neighbours, clusters, components, and naive Bayes are in [[src/Kit/Classical/Geometry/Neighbours]], [[src/Kit/Classical/Geometry/Clusters]], [[src/Kit/Classical/Geometry/Components]], and [[src/Kit/Classical/Geometry/NaiveBayes]].
- Folds and search are in [[src/Kit/Classical/Selection/Folds]] and [[src/Kit/Classical/Selection/Search]].
- The random streams are in [[src/Kit/Random/Sources/Stream]].

## Grill Log

- **Q:** Why are the references computed apart from the package?
  **A:** A reference that shares the package's formulas would repeat any error in them. The separate program uses exact fractions and fifty digits, so the reference does not depend on the package's rounding. _Rejected:_ comparing an estimator with a second run of itself. **RESOLVED**
- **Q:** Why are discrete answers compared exactly?
  **A:** A label or a class is either right or wrong. A tolerance would hide a wrong class behind a near miss. _Rejected:_ a tolerance on labels. **RESOLVED**
- **Q:** Why does only the forest repeat a fit with its seed?
  **A:** The forest is the estimator that draws the most from its stream: a sample per tree. Its repeat and its change under another seed show that the streams are used as stated. _Rejected:_ a repeat check on every seeded estimator, which would double the run time without a new claim. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
