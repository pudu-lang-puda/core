---
type: module
path: "@root/src/Kit/Nn/Layers/Conv.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, layers, conv]
aliases: [Conv, Kit.Nn.Layers.Conv]
---

# Conv

> `@Kit.Nn.Layers.Conv`: one, two, and three dimensional convolutions built from recorded gather and matrix products.

## Purpose

Builds convolution modules for 1D, 2D, and 3D spatial inputs `[N, C, *spatial]`. The forward pass expands windows with recorded gather indexed by [[Patches]], masks padding to zero, contracts channels and kernel positions with the weight through a recorded batched matrix product, reshapes to `[N, outChannels, *outSpatial]`, and adds the bias. Gradients flow to input, weight, and bias through existing recorded operations.

Channels can be split into groups. Each group convolves its own input channels into its own output channels, and a group count equal to the channel count gives a depthwise convolution.

## Interface

### Signatures

```pudu
export type ConvSpec = { kernel: Array[Int], stride: Array[Int], padding: Array[Int], dilation: Array[Int], groups: Int, useBias: Bool }

export fn create(stream: &Stream, name: Str, inChannels: Int, outChannels: Int, spec: &ConvSpec, dtype: DType) -> Drawn[Module]
export fn create1d(stream: &Stream, name: Str, inChannels: Int, outChannels: Int, kernel: Int, stride: Int, padding: Int, dilation: Int, useBias: Bool, dtype: DType) -> Drawn[Module]
export fn create2d(stream: &Stream, name: Str, inChannels: Int, outChannels: Int, kernel: &Array[Int], stride: &Array[Int], padding: &Array[Int], dilation: &Array[Int], useBias: Bool, dtype: DType) -> Drawn[Module]
export fn create3d(stream: &Stream, name: Str, inChannels: Int, outChannels: Int, kernel: &Array[Int], stride: &Array[Int], padding: &Array[Int], dilation: &Array[Int], useBias: Bool, dtype: DType) -> Drawn[Module]
```

### Governance

- Channel counts and kernel extents must be positive; stride extents positive; padding and dilation non-negative; dtype must be floating.
- `groups` must be at least one and must divide both `inChannels` and `outChannels`. Otherwise `create` refuses with `InvalidArgument`.
- Each `ConvSpec` list must have one extent per spatial axis, or it is refused with `InvalidArgument`.
- Weight shape is `[outChannels, inChannels / groups, *kernel]`, drawn with `FanInUniform` (fan-in `inChannels / groups * prod(kernel)`, fan-out `outChannels / groups * prod(kernel)`); bias `[outChannels]` is zeros when enabled.
- `create1d`, `create2d`, and `create3d` are `create` with one group.
- Local parameter names are `weight` and `bias`.
- Forward requires rank `2 + spatialRank` and matching `inChannels`; geometry failures propagate from [[Patches]].

### Linkage

- **Requires:** [[Schemes]], [[Store]], [[Kit]], [[Patches]], [[Structure]], [[Arith]], [[Tape]], [[Tensor]], [[Shape]], [[Error]], [[Stream]].
- **Consumed by:** vision models, tests.

## Algorithm

1. Validate parameters; draw weight and optional bias; insert into a local store.
2. Forward reads the input shape, validates rank and channels, and calls `Patches.windows` with unit dilation list or the given dilation.
3. Flatten the input through recorded reshape to `[total]`; record `Structure.gather` with the window indices and reshape to `[N, C, positions, span]`.
4. Multiply by a constant mask tensor shaped `[positions, span]` to zero padded positions; split the channels into `[N, groups, C / groups, positions, span]`, and permute to `[groups, N, positions, C / groups, span]`.
5. Split the patch rows by group: reshape to `[groups, N * positions, (C / groups) * span]`. Reshape the weight variable to `[groups, outChannels / groups, (C / groups) * span]` and transpose each group's matrix. Record one batched matrix product over the groups.
6. Reshape to `[groups, N, positions, outChannels / groups]`, permute to `[N, outChannels, positions]`, reshape to `[N, outChannels, *outSpatial]`, and add the bias reshaped to `[1, outChannels, 1, ...]` when enabled.

## Negative Logic (Prohibited Paths)

- Do NOT slice raw tensors for patches; recorded gather keeps input gradient flow exact.
- Do NOT gather padded positions without the zero mask; index zero would carry gradient into the wrong element.
- Do NOT reshape patches without permuting channels next to kernel positions; the contraction order must match the weight layout.
- Do NOT accept mismatched channel counts silently.

## Edge Cases

- A kernel larger than the padded input fails with `ShapeMismatch`.
- Dilation greater than one spaces kernel positions inside the padded input.
- A batch extent of one and a spatial extent of one are ordinary cases.
- With padding, all-padded output positions contribute only the bias and route zero gradient to the input.
- With `groups` equal to the channel count, each input channel has its own kernel, and the weight is `[outChannels, 1, *kernel]`.

## Depth

DEPTH DEEP. Patch shaping, mask multiplication, weight contraction, and output reshaping live here for all three spatial ranks. Deletion test: each dimensional constructor would duplicate the recorded patch pipeline.

## Grill Log

- **Q:** Why implement convolution through gather and matmul instead of new conv ops? **A:** Existing recorded gather and matmul already have exact backward rules. _Rationale:_ no new op kinds, and second derivatives come for free. _Rejected:_ dedicated conv and column ops with hand-written backward rules. **RESOLVED**
- **Q:** Why keep weight layout output-major `[out, in, *kernel]`? **A:** It is the conventional convolution layout and reshapes directly into the contraction matrix. _Rationale:_ state dictionaries match standard checkpoints. _Rejected:_ input-major weights. **RESOLVED**
- **Q:** How do groups enter the layout? **A:** The weight's input extent is `inChannels / groups`, and the contraction becomes a batched product with one matrix per group. _Rationale:_ each group's kernels read only that group's channels, so the groups stay independent. **RESOLVED**

## Variants

- Separable convolution has no kind here. Depthwise convolution is the `groups` equal to the channel count case of `ConvSpec`.

## Referenced by

[[Kit.NnTest]]
