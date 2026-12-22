---
type: module
path: "@root/src/Kit/Nn/Modules/PerSample.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, modules, gradients, per-sample]
aliases: [PerSample, Kit.Nn.Modules.PerSample]
---

# PerSample

> `@Kit.Nn.Modules.PerSample`: the gradient of every sample of a batch, kept apart.

## Purpose

Each sample runs alone as a batch of one, with its own forked random stream, and its loss is differentiated on its own. The gradients of all samples are stacked as `[samples, *shape]` for each trainable parameter, so no sample's gradient depends on its neighbours. Running statistics update one row at a time, and those updates are dropped.

## Interface

### Signatures

```pudu
export type Scored = { tape: Tape, prediction: Var, target: Var }
export type SampleLoss = Attempt[Scored, (Tape, Var)]
export type SampleGradients = { losses: Array[Float64], gradients: Store }

export fn gradients(model: &Module, store: &Store, inputs: &Tensor, targets: &Tensor, lossFn: SampleLoss, workers: Int, seed: Int) -> Fallible[SampleGradients]
```

### Governance

- Inputs need at least one row, and targets one entry per row. Otherwise the call is refused with `ShapeMismatch`.
- `workers` below one is refused with `InvalidArgument`. The worker count changes only the speed.
- A sample loss must be a single number, or it is refused with `ShapeMismatch`.
- A sample that does not finish is reported as `ResourceExhausted`.

### Linkage

- **Requires:** [[src/Kit/Nn/Modules/Module]], [[src/Kit/Nn/State/Store]], `Kit.Autograd.Engine.Backward`, `Kit.Autograd.Graph.Tape`, `Kit.Random.Sources.Stream`, `Kit.Tensor.Compose.Join`, `Std.Concurrent`.
- **Consumed by:** [[test/Kit/FunctionTransformTest]].

## Grill Log

- **Q:** Why run each sample as a batch of one rather than masking a batch?
  **A:** Layers that normalize over the batch would otherwise leak one sample into another's gradient. _Rationale:_ independence is structural, not by mask. _Rejected:_ a per-sample mask over a full batch. **RESOLVED**
- **Q:** Why drop running-statistic updates?
  **A:** A statistic over one row is not the statistic of the batch. _Rationale:_ the gradients describe the model, not its moving averages. _Rejected:_ folding single-row updates into the buffers. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/_MOC]]
- [[test/Kit/FunctionTransformTest]]
