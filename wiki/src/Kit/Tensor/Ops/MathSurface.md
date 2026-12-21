---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/MathSurface.pudu
---

# `Kit.Tensor.Ops.MathSurface`

Direct top-level elementwise math surface delegating to `Kit.Tensor.Ops.Elementwise`, `Kit.Tensor.Ops.Math`, and `Kit.Tensor.Ops.Special` without duplicating kernel logic.

## Exports

- Trigonometric & hyperbolic: `acos`, `acosh`, `asin`, `asinh`, `atan`, `atan2`, `atanh`, `cosh`, `sinh`, `tan`
- Rounding & sign: `absolute`, `ceil`, `floor`, `trunc`, `frac`, `sign`, `signbit`, `copysign`
- Exponential, logarithmic & special: `erf`, `erfc`, `erfinv`, `exp2`, `expm1`, `log1p`, `log2`, `log10`, `logaddexp`, `logaddexp2`, `lgamma`, `digamma`, `i0`, `logit`, `sinc`, `xlogy`
- Arithmetic & extrema: `reciprocal`, `remainder`, `fmod`, `hypot`, `heaviside`, `square`, `fmax`, `fmin`, `maximum`, `minimum`

## Grill Log

- **Q**: Should `MathSurface` reimplement scalar math loops or delegate to existing enum-dispatched kernels?
  **A**: Delegate directly to `Elementwise.unary`, `Elementwise.binary`, `Math.unaryMath`, `Math.binaryMath`, `Special.specialUnary`, and `Special.specialBinary` so there is a single source of truth for broadcasting, dtype promotion, and numerical definitions. **Status:** RESOLVED

- **Q**: How do `fmax`/`fmin` differ from `maximum`/`minimum`?
  **A**: `fmax` and `fmin` delegate to `Math.Fmax`/`Math.Fmin` (ignoring NaN when the other operand is finite), while `maximum` and `minimum` delegate to `Elementwise.Maximum`/`Elementwise.Minimum` (propagating NaN). **Status:** RESOLVED

## Referenced by

- [[src/Kit/Tensor/README]]
