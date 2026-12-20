---
type: module
path: "@root/src/Kit/Nn/Init/Schemes.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, init]
aliases: [Schemes, Kit.Nn.Init.Schemes]
---

# Schemes

> `@Kit.Nn.Init.Schemes`: parameter initialization from a seeded stream.

## Purpose

Draws starting parameter tensors from a seeded stream so a model built twice from one seed holds the same parameters on every platform. Every scheme answers the next stream beside the tensor, and dispatch goes through one const table keyed by `Scheme`.

## Interface

### Signatures

```pudu
export type Scheme = | Zeros | Ones | FanInUniform | GlorotUniform | StandardNormal
export type Draw = { stream: Stream, shape: Array[Int], fanIn: Int, fanOut: Int, dtype: DType }
export fn draw(scheme: Scheme, request: Draw) -> Result[(Stream, Tensor), KitError]
```

### Governance

- `DRAWERS` is the const table keyed by `Scheme`; a missing kind fails with `UnsupportedOperation`.
- `FanInUniform` draws uniform in `±1/sqrt(fanIn)`; `GlorotUniform` draws uniform in `±sqrt(6/(fanIn+fanOut))`; both treat non-positive fan counts as one.
- `Zeros` and `Ones` do not consume the stream; random schemes return the advanced stream.

### Linkage

- **Requires:** [[Stream]], [[Create]], [[Tensor]], [[DType]], [[Error]], [[Callback]] (`Mapper`).
- **Consumed by:** every neural layer constructor, which forks streams per parameter.

## Algorithm

1. `draw` looks up `request.stream`'s scheme in `DRAWERS` and calls the drawer.
2. `zerosOf` and `onesOf` call `Create.zeros` and `Create.ones` and return the stream unchanged.
3. `fanInUniform` computes the positive fan-in root bound and calls `Create.uniform`.
4. `glorotUniform` computes the bound from the sum of fan-in and fan-out and calls `Create.uniform`.
5. `standardNormal` calls `Create.normal(0, 1)`.

## Negative Logic (Prohibited Paths)

- Do NOT use a global stream or clock; initialized weights must replay from the seed alone.
- Do NOT branch on scheme kinds outside the table.
- Do NOT divide by a zero fan count; clamp to one.

## Edge Cases

- Empty shapes produce zero-element tensors and still consume no uniform draws for deterministic schemes; random schemes validate through `Create`.
- A nil result from `F.sqrt` falls back to one so a degenerate fan never yields NaN bounds.

## Depth

DEPTH MODERATE. All initializers share one stream contract and one table. Deletion test: each layer constructor would duplicate bound arithmetic and stream threading.

## Grill Log

- **Q:** Why thread the stream through the return value? **A:** Draws are a value transformation; next parameters remain deterministic without mutable state. _Rationale:_ cloning a stream forks identical sequences deliberately. _Rejected:_ a mutable global generator. **RESOLVED**
- **Q:** Why const-table dispatch? **A:** The kind-dispatch law and one place for scheme definitions. _Rationale:_ adding a scheme adds one table entry and one drawer. _Rejected:_ an if-ladder in `draw`. **RESOLVED**

## Variants

- Rejected: Xavier normal and He normal as separate kinds; fan-in uniform, Glorot uniform, and standard normal cover the layer constructors and custom modules can call `Create.normal` directly.

## Referenced by

[[Kit.Nn.Layers.Linear]] · [[Kit.Nn.Layers.Embedding]] · [[Kit.Nn.Layers.Conv]] · [[Kit.Nn.Attention.Attention]] · [[Kit.Nn.Recurrent.Recurrent]]
