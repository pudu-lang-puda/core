---
type: test
path: "@root/test/Kit/AutogradPointwiseTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, autograd, pointwise, gradcheck]
---

# AutogradPointwiseTest

> `@Test.Kit.AutogradPointwiseTest`: derivative qualification for the smooth, selection, and activation operations, with success, failure, regression, and diagnostic cases.

## Contract

The suite runs five fact groups, each checked by a `Rules` schema: `differences`, `closed`, `kinks`, `extremes`, and `refusals`. Each failing line names the operation and the value that failed.

- **Success, central differences:** `sqrt` (at positive points), `sin`, `cos`, `erf`, `softplus`, `abs`, `maximum`, `minimum` (on broadcast operands), `clamp`, `choose`, `leakyRelu`, `elu`, `hardtanh`, and `mish` agree with `Gradcheck` at generic points that avoid kinks.
- **Success, closed forms:** the value, first, and second derivative of `sqrt` at 4, `sin` and `cos` at 0.7, `erf` at 0.5, `softplus` at 0.3, and `elu` at -1 match their closed forms within `1e-12`. The second derivative of `mish` at 0.4 matches a central difference of its first derivative within `1e-8`.
- **Regression, kinks and ties:** `abs` at zero has gradient 0. A `maximum` or `minimum` tie of two equal operands gives each operand 0.5. `clamp` on `-1, 1, -1.5, 1.5` gives gradients `1, 1, 0, 0`, so both bounds pass the gradient.
- **Regression, extremes:** `softplus` at 800 gives `800, 1, 0`, and at -800 gives `0, 0, 0`. `elu` at 800 gives value 800 with gradient 1 and second derivative 0, so it is finite. In `choose`, the side whose `sqrt` slope is infinite at zero does not leak NaN into the other side. The `sqrt` slope at zero is infinite and not masked. `sqrt` of -1 is NaN. `maximum` of a NaN operand is NaN.
- **Failure, refusals:** `clamp` with `low > high` is refused with `InvalidArgument`. `clamp` with a NaN bound is refused with `InvalidArgument`. `choose` with a float mask is refused with `InvalidArgument`. `maximum` of operands with shapes `[2]` and `[3]` is refused with `ShapeMismatch`.

## Grill Log

- **Q:** Why check the clamp bounds with exact values when `Gradcheck` already covers clamp?
  **A:** A finite difference at an exact bound is one-sided, so it cannot tell passing from blocking. An analytic check at the bound is needed to show the gradient passes there. **RESOLVED**
- **Q:** Why check the softplus overflow case with a value and not with `Gradcheck`?
  **A:** Finite-difference checks at moderate inputs cannot show overflow. Only a large input exposes a composed form that returns infinity. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Autograd/Ops/Smooth]], [[src/Kit/Autograd/Ops/Select]], [[src/Kit/Autograd/Composite/Activations]], [[src/Kit/Autograd/Rules/Pointwise]], [[test/Kit/AutogradTest]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Autograd/Ops/Smooth]]
- [[src/Kit/Autograd/Ops/Select]]
- [[src/Kit/Autograd/Composite/Activations]]
- [[src/Kit/Autograd/Rules/Pointwise]]
