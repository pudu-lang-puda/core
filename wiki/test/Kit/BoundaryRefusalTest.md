---
type: test
path: "@root/test/Kit/BoundaryRefusalTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, arch, training, refusal, boundary]
---

# BoundaryRefusalTest

> `@Test.Kit.BoundaryRefusalTest`: each boundary refuses bad shapes, extents, and values with its named error, and accepts one valid input.

## Principle

Each case runs one accepted input and one refused input through the boundary and checks the outcome. A refused case passes only when the error kind is the one named for it. The helper `refusal` returns no line when the outcome is refused with the expected kind, and a line naming the problem otherwise.

## Cases

| Unit | Function | Accepted | Refused |
| ---- | -------- | -------- | ------- |
| [[src/Kit/Arch/Blocks/Moe]] | `updateBalanceBias` | Loads and biases of equal length return the adjusted biases. | Mismatched lengths return `ShapeMismatch`. |
| [[src/Kit/Arch/Modalities/MobileNet]] | `batchNorm2dEval` | An input shaped `[1, C, H, W]` with C-element parameters is normalized. | A rank-3 input, or a parameter without C elements, returns `ShapeMismatch`. |
| [[src/Kit/Arch/Modalities/ImagePreprocess]] | `preprocessShortestEdgeCrop` | Positive source, edge, and crop extents produce a `[1, 3, H, W]` tensor. | A zero or negative source or target extent returns `InvalidArgument` before the resize. |
| [[src/Kit/Training/Ops/Qualification]] | `compareArrays` | Arrays with at least one finite pair return metrics over the finite pairs, with the excluded pairs counted. | Arrays with no finite pair return `InvalidArgument`. |

## Rules

The rules are built by `Rules.schema` over the `BoundaryFacts` record. The suite passes when every refused case returns its named kind and every accepted case returns a value.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `accepted` | `acceptedErrors` | Every accepted input returns a value. The list is empty. |
| `refused` | `refusedErrors` | Every refused input returns the kind named in the table. The list is empty. |
| `counted` | `nonFiniteCount` | `compareArrays` reports the number of excluded non-finite pairs. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Arch/Blocks/Moe]]
- [[src/Kit/Arch/Modalities/MobileNet]]
- [[src/Kit/Arch/Modalities/ImagePreprocess]]
- [[src/Kit/Training/Ops/Qualification]]
