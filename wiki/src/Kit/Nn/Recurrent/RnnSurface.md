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

## Referenced by

- [[src/Kit/Nn/README]]
