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

## Grill Log
- **Q:** How does `perplexity` guard against floating-point overflow on huge losses?
  **A:** Clamps input cross-entropy at 700.0 before `exp`. _Rationale:_ avoids spurious `+Inf` crashes in diagnostics. _Rejected:_ unclamped `exp`. **RESOLVED**

## Referenced by
[[test/Kit/TrainingTest]]
