---
type: module
path: "@root/src/Kit/Nn/Layers/Resample.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, nn, layers, resample, interpolation, grid, sampling]
aliases: [Resample, Kit.Nn.Layers.Resample]
---

# Resample

> `@Kit.Nn.Layers.Resample`: linear resizing and grid sampling over any number of spatial axes, under one alignment rule.

## Purpose

Holds the one definition of linear resizing and of grid sampling that the spatial and functional layers use. An `Alignment` says where a pixel sits on its axis. Under `Corners` the first and last pixels lie on the ends of the axis. Under `Centers` every pixel is an area, and its center is the sampled point. A grid must be read under the rule that made it. Resizing repeats the edge pixel past the end of the input. Sampling outside the input reads zero.

## Interface

### Signatures

```pudu
export type Alignment = | Corners | Centers

export fn resize(input: &Tensor, answer: &Array[Int], alignment: Alignment) -> Fallible[Tensor]
export fn create(name: Str, answer: &Array[Int], alignment: Alignment) -> Fallible[Module]
export fn affineGrid(theta: &Tensor, height: Int, width: Int, alignment: Alignment) -> Fallible[Tensor]
export fn sample(input: &Tensor, grid: &Tensor, alignment: Alignment) -> Fallible[Tensor]
```

`Alignment` derives `Show`, `Ord`, `Encode`, and `Decode`.

### Governance

- `resize` takes `[N, C, *spatial]` and one extent per spatial axis. An input with no spatial axis, or a count of extents that does not match the spatial rank, is refused with `ShapeMismatch`. A zero or negative extent is refused with `InvalidArgument`. The answer is `[N, C, *answer]`.
- `create` builds a module that resizes to the same extents. Its store is empty. An empty extent list or a non-positive extent is refused with `InvalidArgument`.
- `affineGrid` takes matrices `[N, 2, 3]` and positive extents, and answers the grid `[N, height, width, 2]` of `(x, y)` coordinates that each matrix sends the output pixels to. Any other input is refused with `InvalidArgument`.
- `sample` takes an input `[N, C, *spatial]` and a grid `[N, *answer, axes]`, where `axes` is the spatial rank. The last grid axis names the input axes from the last to the first, so a plane is read at `(x, y)`. The answer is `[N, C, *answer]`. A grid whose batch or last extent does not match is refused with `ShapeMismatch`.
- Under `Corners`, an answer index `i` of `n` maps to input position `i * (input - 1) / (n - 1)`, with position zero when `n` is one. Under `Centers`, it maps to `(i + 0.5) * input / n - 0.5`, clamped to `[0, input - 1]`.

### Linkage

- **Requires:** [[Tape]], [[Arith]], [[Structure]], [[Error]], [[Shape]], [[Module]], [[Store]], [[Tensor]], [[Float]], [[Option]].
- **Consumed by:** [[Spatial]] (bilinear interpolation), [[GridAndPool]] (affine grid and 2D sampling), [[FunctionalSurface]] (2D and 3D grid sampling), and the test [[test/Kit/LayerFeatureTest]].

## Algorithm

1. `mixture` builds, for every answer position, the flat input positions it mixes and their weights. It works one spatial axis at a time. Each axis expands every answer position into a low and a high input pixel, with the high pixel repeated at the end of the axis.
2. `resize` multiplies each answer position's corners by their weights and sums them, plane by plane.
3. `create` records the same mixture with the tape: it gathers the mixed pixels, multiplies them by constant weights, and sums the corners with `Structure.sumAlong`.
4. `affineGrid` maps each output pixel's base coordinate through the matrix, using the base function of the alignment.
5. `sample` places each grid point in input coordinates, builds the neighbouring pixels inside the input, and sums them with their weights. Neighbours outside the input are dropped, which gives zero outside.

## Negative Logic (Prohibited Paths)

- Do NOT read a grid under a different alignment from the one that made it. The coordinate maps differ between the two rules.
- Do NOT index an input position outside the spatial extent. Sampling drops such neighbours.
- Do NOT resize with a count of extents that differs from the spatial rank.

## Edge Cases

- An answer extent of one under `Corners` maps every answer position to input position zero.
- An input extent of one repeats its only pixel.
- A sampling point outside the input has no neighbour inside it and answers zero.
- Under `Centers`, an answer index near the edge clamps to the first or last input position.

## Depth

DEPTH DEEP. The alignment rules, the per-axis mixture, the taped resize, the affine grid, and the grid sampler live here. Deletion test: the bilinear resize, the grid sampler, and the affine grid would each repeat the coordinate maps and the neighbour weights.

## Grill Log

- **Q:** Why is the alignment a parameter instead of a fixed rule? **A:** Resizing and sampling read the same coordinate maps, but a grid made under one alignment must be read under that alignment. _Rationale:_ the module doc states that a grid must be read under the rule that it was made with. **RESOLVED**
- **Q:** What happens to a sampling point outside the input? **A:** Its neighbours outside the input are dropped, so the point answers the weighted sum of the neighbours that remain, which is zero when none remain. _Rationale:_ the module doc states that sampling outside the input reads zero. **RESOLVED**
- **Q:** Why does resizing repeat the edge pixel? **A:** `tapAt` gives the last pixel a high neighbour equal to itself. _Rationale:_ the module doc states that resizing repeats the edge. **RESOLVED**

## Referenced by

[[Spatial]] · [[GridAndPool]] · [[FunctionalSurface]] · [[test/Kit/LayerFeatureTest]]
