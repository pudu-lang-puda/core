---
type: module
path: "@root/src/Kit/Training/Metrics/Eval.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, evaluation, metrics]
---

# Eval

> `@Kit.Training.Metrics.Eval`: perplexity, accuracy, precision, recall, F1, MSE, and MAE evaluation metrics.

## Classification report

`classificationReport` takes predicted and true labels of equal, non-zero length. Accuracy is the share of rows whose labels are equal. Precision, recall, and F1 score class `1` against every other class: a row is a true positive when it is predicted `1` and true `1`, a false positive when it is predicted `1` and the true label is any other class, and a false negative when the true label is `1` and the prediction is any other class. Precision and recall are zero when their denominators are zero, and F1 is zero when precision plus recall is zero. Unequal or empty inputs are refused with `ShapeMismatch`.

`mseMetric` and `maeMetric` average the squared and the absolute difference of equal-length, non-empty inputs, and refuse other lengths with `ShapeMismatch`.

## Grill Log
- **Q:** How does `perplexity` guard against floating-point overflow on huge losses?
  **A:** Clamps input cross-entropy at 700.0 before `exp`. _Rationale:_ avoids spurious `+Inf` crashes in diagnostics. _Rejected:_ unclamped `exp`. **RESOLVED**

## Referenced by
[[test/Kit/TrainingTest]] · [[src/Kit/Training/Metrics/Classification]] · [[test/Kit/MetricReferenceTest]]
