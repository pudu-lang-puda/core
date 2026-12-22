---
type: module
path: "@root/src/Kit/Classical/Geometry/NaiveBayes.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, geometry, naive-bayes]
aliases: [NaiveBayes, Kit.Classical.Geometry.NaiveBayes]
---

# NaiveBayes

> `@Kit.Classical.Geometry.NaiveBayes`: Gaussian naive Bayes, with per-class normal densities and smoothed variances.

## Purpose

Scores each class by its share of the rows and by the normal density of each column. Columns are treated as independent given the class. Smoothing keeps a variance from being zero.

## Interface

### Signatures

```pudu
export type NaiveBayes = { classes: Array[Float64], shares: Array[Float64], means: Array[Array[Float64]], variances: Array[Array[Float64]] }

export fn fitNaiveBayes(table: &Table, smoothing: Float64) -> Fallible[NaiveBayes]
export fn classProbabilities(model: &NaiveBayes, features: &Tensor) -> Fallible[Array[Array[Float64]]]
export fn predictNaiveBayes(model: &NaiveBayes, features: &Tensor) -> Fallible[Array[Float64]]
```

### Governance

- `smoothing` must be finite and not negative. Any other value is refused with `InvalidArgument`.
- `classes` are the distinct targets from [[src/Kit/Classical/Data/Table]], sorted ascending.
- `shares` are the class counts divided by the row count.
- Each class and column has a mean and a population variance over that class's rows.
- The smoothing amount is `smoothing` times the largest column variance over all rows, taken over the columns. It is added to every variance.
- A variance that is not positive after smoothing is refused with `UndefinedResult`. The message names the column and the class. This occurs when the smoothing is zero and a class has a constant column.
- `classProbabilities` answers, for each row, the probability of each class in the order of `classes`. Log scores are shifted by their largest value before exponentiation, so small densities do not underflow to a total of zero.
- `predictNaiveBayes` answers the class with the largest probability, using `decided`. Equal probabilities go to the lowest class.
- A width that differs from the fitted width is refused with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]], [[src/Kit/Classical/Trees/Tree]] (`decided`), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Numeric/Elementary]] (`log`), [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. Find the classes and their counts. Compute the shares.
2. For each class, compute the mean and the population variance of each column.
3. Compute the largest column variance over all rows, multiply by the smoothing, and add the product to every variance.
4. For each row and class, sum the log share and the log normal density over the columns.
5. Shift each row's log scores by their largest value, exponentiate, and divide by the total.

## Negative Logic (Prohibited Paths)

- Do NOT multiply densities directly. Products of small densities underflow to zero.
- Do NOT add smoothing to the means. Smoothing only widens the densities.

## Edge Cases

- A class with one row has variance zero before smoothing, so smoothing must be positive.
- A single class is fitted, and every probability is one.

## Depth

DEPTH MODERATE. Two functions over one record. The smoothing rule is the part a caller would otherwise choose differently. Deletion test: the log-space sum would be repeated by each caller, and the underflow would return.

## Grill Log

- **Q:** Why is the smoothing scaled by the largest column variance?
  **A:** The scale follows the data, so the same smoothing value works on columns of any unit. _Rejected:_ a fixed additive constant, which depends on units. **RESOLVED**
- **Q:** Why are the sums taken in logarithms?
  **A:** Densities of many columns multiply to values that underflow. Logarithms add, and the result stays exact. _Rejected:_ direct products. **RESOLVED**
- **Q:** Why is a zero variance refused?
  **A:** A zero variance makes the density undefined at any other value. The refusal names the cause. _Rejected:_ a silent floor on the variance. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[test/Kit/ClassicalTest]]
