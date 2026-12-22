---
type: test
path: "@root/test/Kit/HigherOrderTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, autograd, higher-order, jacobian, hessian]
---

# HigherOrderTest

> `@Test.Kit.HigherOrderTest`: qualification for exact Jacobians, Hessians, and products from the tape, checked against closed forms, with success, failure, and refusal cases.

## Contract

The suite runs three fact groups, each checked by a `Rules` schema: `exact`, `checks`, and `refusals`. Each failing line names the operator and the entry that differs.

- **Success, exact operators:** `jacobian`, `hessian`, `hvp`, `vhp`, and `vjp` match their closed forms at absolute tolerance `1e-12` on products of the inputs, where the Jacobian, Hessian, and products are known exactly.
- **Success, linear functions:** a linear function has a zero Hessian, and its `hvp` answers zero.
- **Success, float32:** a float32 input gives a Jacobian that matches the closed form at `1e-6`, the precision of the dtype.
- **Success, checks:** `gradgradcheck` accepts a function whose exact Hessian is right, and `numericalJacobian` agrees with the closed-form slope of a square at a point.
- **Failure, refused steps:** `numericalJacobian` refuses a step that rounds to zero in float32, and a NaN step.
- **Failure, refused shapes:** `hessian` refuses a vector function. `hvp` refuses a direction shorter than the input, and `vjp` refuses a weighting shorter than the output.

## Grill Log

- **Q:** Why compare against closed forms at `1e-12` and not against central differences?
  **A:** Differences would test the operator against an approximation with its own error. Closed forms give an exact expected value, so a failure means the operator is wrong. **RESOLVED**
- **Q:** Why include a linear function and a float32 input?
  **A:** A linear function has a Hessian of exactly zero, which catches a spurious second-order term. Float32 catches a step that rounds away, which differences would answer as zero. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Autograd/Engine/HigherOrder]], [[src/Kit/Autograd/Engine/DualApi]], [[src/Kit/Autograd/Engine/Backward]], [[test/Kit/AutogradTest]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Autograd/Engine/HigherOrder]]
