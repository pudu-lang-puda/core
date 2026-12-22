---
type: module
path: "@root/src/Kit/Classical/Linear/LeastSquares.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, linear, least-squares, ridge]
aliases: [LeastSquares, Kit.Classical.Linear.LeastSquares]
---

# LeastSquares

> `@Kit.Classical.Linear.LeastSquares`: ordinary and ridge linear regression, solved by an orthogonal factorisation.

## Purpose

Fits a line through a table by least squares. With a positive penalty it fits ridge regression. The solver never forms the normal equations. Forming them squares the condition number, and that loses digits that a factorisation keeps.

## Interface

### Signatures

```pudu
export type LinearModel = { weights: Array[Float64], intercept: Float64 }

export fn fitLinear(table: &Table, penalty: Float64) -> Fallible[LinearModel]
export fn predictLinear(model: &LinearModel, features: &Tensor) -> Fallible[Array[Float64]]
```

### Governance

- `penalty` must be finite and not negative. Any other value is refused with `InvalidArgument`.
- Columns and targets are centred by their means. The penalty never touches the intercept.
- The intercept is the target mean minus the weights dotted with the column means.
- With penalty zero the fit is ordinary least squares. With a positive penalty it minimises the squared error plus `penalty` times the squared weights.
- With penalty zero, a table with no more rows than columns is refused with `UndefinedResult`. A column that rounding cannot tell from a mix of the columns before it is refused with `UndefinedResult` as well. The message names the column.
- `predictLinear` refuses a width that differs from the weight count with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]], [[src/Kit/Tensor/Ops/Decomp]], [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[src/Kit/Classical/Linear/Logistic]] (the `LinearModel` record and `predictLinear`).

## Algorithm

1. Compute the column means and the target mean. Subtract them to get the centred matrix `X` and the centred targets `y`.
2. With a positive penalty, stack `sqrt(penalty)` times the identity under `X`, and zeros under `y`. With penalty zero the system is `X` and `y`.
3. Factor the system by Householder reflections, `A = Q R`.
4. Project the targets onto the columns of `Q`. Solve `R w = Qᵀ b` by back substitution. A diagonal entry of `R` no larger than the largest diagonal entry times the rounding unit times the row count of the system is refused with `UndefinedResult`.
5. Set the intercept from the means.

## Negative Logic (Prohibited Paths)

- Do NOT solve the normal equations `XᵀX w = Xᵀy`. The condition number of `XᵀX` is the square of that of `X`.
- Do NOT penalise the intercept. A penalty on the intercept would pull the fit toward zero for no reason.
- Do NOT answer a rank-deficient fit with a pseudo-inverse. That choice is a default the caller did not make.

## Edge Cases

- Rows no more than columns, with penalty zero, is refused with `UndefinedResult`.
- A positive penalty makes the augmented system full rank, so the fit answers whenever the columns are not constant under the penalty.

## Depth

DEPTH DEEP. Two functions. The factorisation hides the squared condition number, and the penalty root is the only way to add the penalty without a second solver. Deletion test: the callers would each need a solver and its rank rule.

## Grill Log

- **Q:** Why is the solve done by factorisation and not by normal equations?
  **A:** Normal equations square the condition number, so small differences in the data change the answer more. A factorisation keeps the digits. _Rejected:_ normal equations, which are shorter to write. **RESOLVED**
- **Q:** Why is the intercept not penalised?
  **A:** The intercept is the level of the targets. Shrinking it toward zero would bias every prediction. _Rejected:_ penalising all weights including the intercept. **RESOLVED**
- **Q:** Why is a rank-deficient fit refused and not solved with a pseudo-inverse?
  **A:** A pseudo-inverse picks one of many answers without telling the caller. The refusal names the problem. _Rejected:_ the minimum-norm answer as a silent default. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Data/Table]]
- [[src/Kit/Classical/Linear/Logistic]]
- [[test/Kit/ClassicalTest]]
