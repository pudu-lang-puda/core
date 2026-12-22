---
type: module
unit: nn
tier: Recurrent
source: src/Kit/Nn/Recurrent/Cells.pudu
---

# `Kit.Nn.Recurrent.Cells`

Stateless single-step recurrent cells (`rnnCell`, `gruCell`, `lstmCell`) operating directly on `Kit.Tensor` inputs and hidden states.

## Exports

- `rnnCell`, `gruCell`, `lstmCell`

## Governance

- The rectified state of `rnnCell` reads `Elementary.larger`, so an undefined pre-activation stays undefined rather than becoming zero.

## Grill Log

- **Q**: Why expose stateless `Cells` alongside tape-recorded `Recurrent`?
  **A**: Supports fast single-step inference and rollout loops without autograd tape overhead.

## Referenced by

- [[src/Kit/Nn/README]]
