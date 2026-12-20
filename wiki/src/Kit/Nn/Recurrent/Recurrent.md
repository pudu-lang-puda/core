---
type: module
path: "@root/src/Kit/Nn/Recurrent/Recurrent.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, recurrent, lstm, gru]
aliases: [Recurrent, Kit.Nn.Recurrent.Recurrent]
---

# Recurrent

> `@Kit.Nn.Recurrent.Recurrent`: LSTM and GRU sequence modules over recorded timestep operations.

## Purpose

Builds single-layer LSTM and GRU modules over batch-first sequences `[B, T, I]`, answering `[B, T, H]`. Each gate has separate input and hidden weights plus a bias, so timestep arithmetic is recorded matrix products, additions, activations, and multiplications on the tape. Timestep inputs are selected by recorded gather after permuting time first; per-timestep hidden states are assembled into a sequence by recorded row scatter-add and summation, preserving gradients through every timestep.

## Interface

### Signatures

```pudu
export fn lstm(stream: &Stream, name: Str, inputSize: Int, hidden: Int, dtype: DType) -> Result[(Stream, Module), KitError]
export fn gru(stream: &Stream, name: Str, inputSize: Int, hidden: Int, dtype: DType) -> Result[(Stream, Module), KitError]
```

### Governance

- `inputSize` and `hidden` must be positive; dtype must be floating (`InvalidArgument` otherwise).
- LSTM gates are `input`, `forget`, `output`, and `cell`; GRU gates are `reset`, `update`, and `candidate`. Each gate owns `input_<gate>` `[I, H]`, `hidden_<gate>` `[H, H]`, and `bias_<gate>` `[H]`.
- Weights draw `FanInUniform` with fan-in `inputSize` for input weights and `hidden` for hidden weights; biases are zeros.
- Forward requires input rank three with last extent `inputSize` (`ShapeMismatch` otherwise) and non-empty time (`InvalidArgument` otherwise); initial hidden and cell states are zeros of shape `[B, H]`.
- Gate equations follow standard LSTM and GRU semantics with sigmoid and tanh activations recorded through autograd. Output is `[B, T, H]`.

### Linkage

- **Requires:** [[Schemes]], [[Store]], [[Kit]], [[Structure]], [[Arith]], [[Tape]], [[Tensor]], [[Create]], [[Shape]], [[Error]].
- **Consumed by:** sequence models, tests.

## Algorithm

1. Constructors validate dimensions and dtype and draw twelve LSTM parameters or nine GRU parameters into a local store.
2. Forward permutes input to `[T, B, I]`, creates zero hidden and cell constants `[B, H]`, and initializes an empty output-rows list.
3. For each timestep `t`, records gather of row `t` from the time-first input, reshapes to `[B, I]`, and computes each gate as `inputProjection + hiddenProjection + bias` with its activation.
4. LSTM updates `c = forget * c + input * cell` and `h = output * tanh(c)`; GRU computes `r`, `z`, `n = tanh(candidateInput + r * candidateHidden)` and `h = (1 - z) * n + z * h`.
5. For each timestep, reshapes `h` to `[1, B * H]`, records `scatterAdd` into `T` rows at `[t]`, sums all timestep row tensors with recorded additions, reshapes to `[T, B, H]`, permutes to `[B, T, H]`, and returns it.

## Negative Logic (Prohibited Paths)

- Do NOT mutate hidden state outside the tape; every timestep reads the previous variable.
- Do NOT slice timesteps with raw views; recorded gather keeps the input gradient routed to the right timestep.
- Do NOT stack outputs with a raw tensor concatenation; the recorded scatter-add assembly keeps gradients flowing to every timestep.
- Do NOT accept sequence length zero.

## Edge Cases

- `T == 1` produces one scatter-add into extent one; the result is the single hidden state reshaped batch-first.
- Batches of one are ordinary; the initial zero states are constants.
- Repeated/non-contiguous time selection uses the same scatter-add accumulation; each row is unique here so no accumulation collisions occur.
- Dropout is not applied inside recurrent modules; callers place `Dropout` between timesteps if desired.

## Depth

DEPTH DEEP. Gate construction, timestep loop, state recurrence, and sequence assembly live here for both cells. Deletion test: each cell would duplicate parameter layout, timestep gather, and sequence assembly.

## Grill Log

- **Q:** Why separate input and hidden weights per gate instead of one fused matrix? **A:** Separate weights keep each timestep's product shapes obvious and avoid raw slicing of gate outputs. _Rationale:_ gate selection is then four independent recorded projections, with no unrecorded slices. _Rejected:_ fused `[I + H, 4H]` weights requiring a recorded split op. **RESOLVED**
- **Q:** Why assemble outputs by scatter-add and sum? **A:** The op pair gather/scatter-add is already recorded and differentiable; a raw stack would break the tape. _Rationale:_ no new concatenation op, and the gradient of each row returns to its timestep. _Rejected:_ adding a concat op solely for the recurrent output. **RESOLVED**

## Variants

- Rejected: multi-layer or bidirectional stacks in this module; they can be composed by wrapping recurrent modules after this unit stabilizes.

## Referenced by

[[Kit.NnTest]]
