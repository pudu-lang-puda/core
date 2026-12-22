---
type: test
path: "@root/test/Kit/ModuleSurfaceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, nn, pruning, containers, parametrize, recurrent, transformer]
---

# ModuleSurfaceTest

> `@Test.Kit.ModuleSurfaceTest`: pruning counts, containers, packed sequences, deferred layers, parametrizations, and transformer stacks behave as described, and malformed calls are refused.

## Principle

Each claim runs one behaviour and records whether it was seen. A claim that fails with an error records the error message. The refusal group runs malformed calls and records each one that is accepted. The suite passes when no claim is unseen and no malformed call is accepted.

## Cases

| Claim | What it checks |
| ----- | -------------- |
| Pruned fractions | 0.29 of 100 entries prunes 29 weights for L1 pruning and for random unstructured pruning. 0.7 of 10 rows prunes 28 entries for row pruning and for random structured pruning. 0.55 across two tensors of 140 entries prunes 77. |
| Smallest entries | L1 pruning at 0.5 keeps the two largest magnitudes and records their mask. Row pruning at 0.5 removes the row with the smaller norm. |
| Pruned state | Pruned weights are recorded in the store, and after the pruning entry is removed, one weight remains with its pruned values. |
| Containers | Module and parameter lists keep their order, and dictionaries answer by key. |
| Packed sequences | Packing orders sequences by length. Unpacking restores the batch order and the padding, in batch-first and time-first layouts. |
| Parametrizations | Parametrizations compose, bake into the stored weight, move between stores, and are cached. |
| Normalized weights | Weight norm, orthogonal, and spectral normalization give the stated norms. |
| Deferred layers | Lazy linear, convolution, and batch norm layers take their input width from the first input and report their parameter counts. |
| Transformer | A two-layer encoder and decoder has 808 weights. Every weight has a gradient above 1e-12 except the key biases, whose gradient is zero: adding one amount to every key moves every score of a query alike, and the softmax cancels it. Changing a late source value changes the first four outputs. |
| Recurrent stack | A two-layer recurrent stack returns outputs of shape `[4, 2, 2]` and last states of shape `[2, 2, 2]`. The last output equals the top layer's final state. |

## Refusals

These calls must be refused, and the suite records any that is accepted:

- a fusion with too few running means, and a convolution fusion with too few scales
- a container lookup for an absent module
- packing with lengths that are not in descending order while enforcing sorted order
- removing a mask that was never set
- a deferred instance norm over the wrong rank
- an integer dtype passed to parameter initialization

## Rules

The rules are built by `Rules.schema` over the `SurfaceFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `unseen` | `unseen` | Every claimed behaviour is seen. The list is empty. |
| `accepted` | `accepted` | Every malformed call is refused. The list is empty. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/State/Pruning]]
- [[src/Kit/Nn/State/Utils]]
- [[src/Kit/Nn/Layers/GradClipExt]]
