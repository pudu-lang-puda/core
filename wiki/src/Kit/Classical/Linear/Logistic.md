---
type: module
path: "@root/src/Kit/Classical/Linear/Logistic.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, linear, logistic]
aliases: [Logistic, Kit.Classical.Linear.Logistic]
---

# Logistic

> `@Kit.Classical.Linear.Logistic`: two-class logistic regression, fitted by damped Newton steps.

## Purpose

Estimates the probability that a row belongs to class one. The fit minimises the summed log loss and, with a penalty, the squared weights. The model is a `LinearModel`, so it shares the prediction shape of the linear regression.

## Interface

### Signatures

```pudu
export type LogisticSettings = { penalty: Float64, steps: Int, tolerance: Float64 }

export fn fitLogistic(table: &Table, settings: &LogisticSettings) -> Fallible[LinearModel]
export fn probabilities(model: &LinearModel, features: &Tensor) -> Fallible[Array[Float64]]
export fn predictLogistic(model: &LinearModel, features: &Tensor) -> Fallible[Array[Float64]]
export fn sigmoid(x: Float64) -> Float64
```

### Governance

- The targets must be exactly the two classes `0.0` and `1.0`. Any other set of values, including one class only, is refused with `InvalidArgument`.
- `penalty` and `tolerance` must be finite and not negative. `steps` must be at least one. Each refusal is `InvalidArgument` and names the setting.
- The objective is the summed log loss plus `penalty / 2` times the squared weights. The intercept is not penalised.
- `probabilities` answers the logistic function of the intercept plus the weights dotted with each row. `sigmoid` is `1 / (1 + e^-x)`, computed without overflow on either side.
- `predictLogistic` answers `1.0` where the score is at least zero, which is a probability of at least one half, and `0.0` otherwise.
- If the weights still move after `steps` steps, the call is refused with `UndefinedResult`. This is the case for classes that a plane separates when there is no penalty.
- A width that differs from the weight count is refused with `ShapeMismatch`, as in [[src/Kit/Classical/Linear/LeastSquares]].

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]], [[src/Kit/Classical/Linear/LeastSquares]] (the `LinearModel` record and `predictLinear`), [[src/Kit/Tensor/Ops/Decomp]], [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Numeric/Elementary]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Trees/Boosting]] (the `sigmoid` link), [[test/Kit/ClassicalTest]].

## Algorithm

1. Start with zero weights. The intercept is the last weight, and its column is ones.
2. At each step, compute the gradient and the Hessian of the penalised objective. The penalty adds `penalty` to the diagonal of the Hessian for every weight except the intercept.
3. Solve the Newton system for the step. A system with no solution is refused with `UndefinedResult`.
4. Try the full step. Halve it, up to forty times, until the cost does not rise. If no halving lowers the cost, return the current weights as the fit.
5. Apply the step. Stop when the largest change in any weight is within `tolerance`. If `steps` steps pass first, refuse with `UndefinedResult`.

## Negative Logic (Prohibited Paths)

- Do NOT stop on a fixed number of steps and return the result. A fit that has not converged is not an answer.
- Do NOT threshold at any value other than one half. The default cut is the one the model's probabilities define.

## Edge Cases

- Classes a plane separates have no finite answer without a penalty. The weights grow until the steps run out, so the call is refused.
- A penalty of zero with separable classes is refused. A positive penalty bounds the weights and gives an answer.

## Depth

DEPTH DEEP. Three functions with one shared objective. The convergence rule and the refusal for separable classes are the parts that matter. Deletion test: callers would each choose their own stopping rule, and separable data would return unbounded weights.

## Grill Log

- **Q:** Why are separable classes refused and not returned after the last step?
  **A:** The weights keep growing, so the last step is arbitrary. The refusal tells the caller a penalty is needed. _Rejected:_ returning the last iterate. **RESOLVED**
- **Q:** Why is the intercept not penalised?
  **A:** The same reason as in linear regression: the intercept sets the base rate and should not shrink. _Rejected:_ penalising the intercept. **RESOLVED**
- **Q:** Why is the decision cut one half?
  **A:** A probability of one half is the point where the two classes are equally likely. _Rejected:_ a cut chosen from the class counts. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Linear/LeastSquares]]
- [[test/Kit/ClassicalTest]]
