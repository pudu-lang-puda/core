---
type: module
unit: tensor
tier: Ops
source: src/Kit/Tensor/Ops/FinalExt.pudu
---

# `Kit.Tensor.Ops.FinalExt`

Remaining portable tensor, linear-algebra, and spectral utilities: `histogram` with bin edges, `luUnpack`, `householderProduct`, `lobpcgTop1`, `tensorinv`, `tensorsolve`, `hfft2`, `ihfft2`, `complexConj`, `complexAngle`, and `fft2Magnitude`.

## Exports

- `HistogramResult`, `LuUnpacked`, `EigenPair`
- `histogram`, `luUnpack`, `householderProduct`, `lobpcgTop1`
- `tensorinv`, `tensorsolve`, `hfft2`, `ihfft2`, `complexConj`, `complexAngle`, `fft2Magnitude`

## Grill Log

- **Q**: Why does `tensorinv` reshape to `[leftProd, rightProd]` before calling `Decomp.inv`?
  **A**: Reduces N-D tensor inversion directly to exact LU-based 2D matrix inversion with zero duplicated solver logic.

## Referenced by

- [[src/Kit/Tensor/README]]
