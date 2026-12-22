---
type: module
unit: nn
tier: Recurrent
source: src/Kit/Nn/Recurrent/RnnSurface.pudu
---

# `Kit.Nn.Recurrent.RnnSurface`

Stateless ReLU and Tanh Elman RNN cells, multi-step sequence rollouts (`rnnRelu`, `rnnTanh`), and dequantizing wrappers for quantized GRU, LSTM, and Elman RNN cells.

## Exports

- `rnnReluCell`, `rnnTanhCell`
- `rnnRelu`, `rnnTanh`
- `quantizedGruCell`, `quantizedLstmCell`, `quantizedRnnReluCell`, `quantizedRnnTanhCell`

## Grill Log

- **Q**: How does `RnnSurface` reuse `Kit.Nn.Recurrent.Cells`?
  **A**: `rnnReluCell` and `rnnTanhCell` delegate directly to `Cells.rnnCell`, multi-step rollouts iterate over time steps of `[seqLen, batch, inDim]`, and quantized cells dequantize affine-quantized weight matrices `(q - zeroPoint) * scale` before calling `Cells.gruCell`, `Cells.lstmCell`, and `Cells.rnnCell`. **RESOLVED**
- **Q**: What validation applies to quantized cell scales?
  **A**: Both `scaleIh` and `scaleHh` must be finite and strictly positive, refusing invalid scales with `Error.InvalidArgument`. **RESOLVED**

- **Q**: What dtype does a dequantized weight take?
  **A**: A weight stored in a floating dtype keeps it. A weight stored as whole numbers takes the floating dtype of the cell's input `x`, because `(q - zeroPoint) * scale` is a fraction that whole-number storage cannot hold. _Rationale:_ the cell computes in the dtype of its input, so its weights match it. _Rejected:_ the whole-number dtype of the stored weights. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
