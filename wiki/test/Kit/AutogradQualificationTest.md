---
type: test
path: "@root/test/Kit/AutogradQualificationTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, autograd, gradcheck, hessian, jvp, views, broadcasting]
---

# AutogradQualificationTest

> `@Test.Kit.AutogradQualificationTest`: Systematic derivative qualification covering first-order finite-difference gradcheck across all differentiable ops, second-order exact Hessian-vector products via double backward, forward-mode JVP vs finite differences, broadcast gradient reduction, non-contiguous transposed/sliced views, multi-consumer shared-parameter accumulation, and extreme-scale numerical stability.

## Grill Log
- **Q:** How does this suite prove higher-order differentiation works rather than just first-order backward?
  **A:** Differentiates `f(x) = sum(x^3)` twice on the recorded tape (`Backward.backward` over `dy/dx = 3x^2`) and asserts the resulting second derivative matches exact `6x` to `< 1e-11`, alongside full finite-difference `Gradcheck` across every arithmetic, structural, and composite activation op. **RESOLVED**
