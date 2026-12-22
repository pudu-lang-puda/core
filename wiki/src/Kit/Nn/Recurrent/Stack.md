---
type: module
path: "@root/src/Kit/Nn/Recurrent/Stack.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, recurrent, stack, lstm, gru, bidirectional]
aliases: [Stack, Kit.Nn.Recurrent.Stack]
---

# Stack

> `@Kit.Nn.Recurrent.Stack`: recurrent layers in depth and in both directions.

## Purpose

Builds a recurrent stack from the single-layer sequence modules of [[Recurrent]]. Each layer runs one cell per direction, joins their answers along the feature axis, and feeds the joined answer to the next layer. A backward cell reads the sequence in reverse, and its answer is turned back so that every time step holds an answer that saw the steps after it. Dropout acts between layers and never on the last answer.

## Interface

### Signatures

```pudu
export type CellKind = | Lstm | Gru
export type Direction = | Forward | Backward | Bidirectional
export type StackSpec = { cell: CellKind, inputSize: Int, hidden: Int, layers: Int, direction: Direction, dropout: Float64 }
export type CellBuilder = fn(&Stream, Str, Int, Int, DType) -> Drawn[Module]

export fn outputSize(spec: &StackSpec) -> Int
export fn create(stream: &Stream, name: Str, spec: &StackSpec, dtype: DType) -> Drawn[Module]
```

`CellKind` and `Direction` derive `Show`, `Ord`, `Encode`, and `Decode`. `StackSpec` derives `Show`, `Ord`, `Encode`, and `Decode`.

### Governance

- A stack needs at least one layer. `create` refuses a smaller count with `InvalidArgument`.
- The dropout rate is checked by building a dropout module, so a rate outside the range that dropout accepts is refused by the same rule.
- `outputSize` is `hidden` times the number of directions: one for `Forward` and `Backward`, two for `Bidirectional`.
- `create` answers a module that takes `[batch, time, inputSize]` and answers `[batch, time, outputSize(spec)]`. Any other input rank is refused with `ShapeMismatch`.
- Cells are named `forward_<depth>` and `backward_<depth>`. Each cell's parameters are merged under its own name prefix.
- The first layer reads `inputSize` features. Each later layer reads `outputSize(spec)` features.
- Dropout is applied before every layer except the first, so it acts between layers. The last answer is not dropped.

### Linkage

- **Requires:** [[Recurrent]] (`lstm`, `gru`), [[Dropout]], [[Compose]], [[Module]], [[Store]], [[Stream]], [[Structure]], [[Tape]], [[Shape]], [[Error]], [[DType]].
- **Consumed by:** [[test/Kit/LayerFeatureTest]].

## Algorithm

1. `create` builds the layers in order. For each layer and each direction it calls the cell builder from the const `CELLS` table, keyed by `CellKind`, and merges the cell's parameters under its prefix.
2. The directions of a layer are listed by `WAYS`, keyed by `Direction`. `Bidirectional` lists the forward way and then the backward way.
3. The forward function checks the input rank. For each layer it applies dropout when the layer is not the first.
4. For each direction it reverses the time axis when the way is backward, runs the cell, and reverses the output back.
5. The answers of the directions are concatenated along the feature axis, and the joined answer becomes the input of the next layer.

## Negative Logic (Prohibited Paths)

- Do NOT drop the last answer. Dropout acts between layers only.
- Do NOT join the directions along the time axis. They join along the feature axis.
- Do NOT leave a backward answer in reversed time order. The answer is turned back before it is joined.
- Do NOT build a cell kind by a match chain. Each cell builder is an entry in the const table.

## Edge Cases

- One layer with `Forward` is a single recurrent sequence module with the stack's names.
- A `Bidirectional` stack doubles the feature width at every layer, so the next layer reads `2 * hidden` features.
- A sequence of length one is unchanged by the time reversal, so the backward cell reads the same single step.
- Zero layers, and a rank other than three, are refused before any cell is run.

## Depth

DEPTH DEEP. The layer loop, the direction table, the time reversal, the feature join, and the dropout placement live here. Deletion test: the LSTM and GRU stacks would each repeat the direction handling and the layer wiring.

## Grill Log

- **Q:** How is a bidirectional layer built? **A:** As one cell over the sequence and one cell over its reverse. The reversed cell's answer is turned back before the two answers are joined on the feature axis. _Rationale:_ the module doc states that every step sees the steps after it through the backward cell. **RESOLVED**
- **Q:** Why is dropout never applied to the last answer? **A:** `forward` applies dropout only when the layer index is greater than zero, before that layer runs. The last layer's answer is returned without dropout. _Rationale:_ the module doc states that dropout acts between layers. **RESOLVED**
- **Q:** How does the stack choose its cell? **A:** The const table `CELLS` maps each `CellKind` to its builder, and the direction table `WAYS` maps each `Direction` to its list of readings. _Rationale:_ the factory-table rule for closed sums keeps the per-call work to one lookup. **RESOLVED**

## Referenced by

[[test/Kit/LayerFeatureTest]]
