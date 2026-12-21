---
type: module
unit: research
tier: Probabilistic
source: src/Kit/Research/Probabilistic/IdentityTransform.pudu
---

# `Kit.Research.Probabilistic.IdentityTransform`

Bijective identity transform constructor (`identityTransform`) returning a `TransformSpec` bundle whose `forward`, `inverse`, and `logAbsDetJacobian` operations satisfy `forward(x) = x`, `inverse(y) = y`, and `logAbsDetJacobian(x) = zerosLike(x)`.

## Exports

- `TransformOp`, `TransformSpec`
- `identityTransform`

## Grill Log

- **Q**: Why expose `TransformSpec` with `TransformOp` fields instead of inline function types?
  **A**: Pudu grammar prohibits inline `fn(...)` types in signatures and record fields; aliasing `Kit.Core.Functions.Callback.TryProjection[Tensor, Tensor, KitError]` keeps the bundle type-safe and composable.
- **Q**: Why does `identityTransform` preserve the input tensor's dtype on `forward`, `inverse`, and `logAbsDetJacobian`?
  **A**: Returning `Ok(*x)` for `forward`/`inverse` and `Create.zeros(&x.shape, x.dtype)` for `logAbsDetJacobian` preserves exact shape, dtype, and element values without lossy casting, while tagging `kind: Transforms.IdentityTransform` for interoperability with `Kit.Research.Probabilistic.Transforms`.

## Referenced by

- [[src/Kit/Research/README]]
