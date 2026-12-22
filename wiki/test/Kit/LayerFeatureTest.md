---
type: test
path: "@root/test/Kit/LayerFeatureTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, nn, layers, convolution, pooling, resample, recurrent]
---

# LayerFeatureTest

Qualification suite for the layer features that extend the basic layers: grouped convolution, rounded-up pooling, pixel-center resizing and grid sampling, stacked and bidirectional recurrence. Each feature must equal a simpler part built from the basic layers, or an independent value, and its gradients must agree with central differences. The file holds one suite, `LayerFeature`, with one test case, "layer features equal their simpler parts". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Every behaviour is a `Claim` record with a name and whether it was seen. Tensors are sine ramps of a fixed pattern, so the run repeats exactly.

Values are compared with a tolerance of `1e-12` where the claim is an identity, and with `1e-7` for slopes. Slopes use central differences with a step of `1e-5`. Each recorded slope is compared with the central difference for every input element and every parameter element.

## Claims

| Claim | Check |
| ----- | ----- |
| Groups convolve apart | A grouped convolution over four channels in two groups equals the two plain convolutions over their own channel halves, joined along the channel axis. |
| Grouped convolution has the right slopes | A depthwise convolution with three groups has six parameters, and both grouped layers agree with central differences. |
| Rounding up keeps the overhanging window | A pool of kernel three and stride two over six values keeps the window that hangs over the end, giving `[3, 5, 6]` for the maximum and `[2, 4, 5.5]` for the average. Rounding down gives `[3, 5]`. |
| No window starts in the far padding | A window that would start past the padded end is not kept, and max and average pooling slopes agree with central differences. |
| Resizing lines up pixel centers | Resizing under the center rule matches independently computed values for a plane, a line, and a volume. |
| Grids and samples follow one rule | An affine grid and its samples match independent values under the center rule, and an identity transform reads every pixel back under both rules. |
| A resize layer learns | A resize module equals the plain resize under both rules, and its slopes agree with central differences. |
| Two ways are two cells | A bidirectional layer equals a forward cell over the sequence joined with a backward cell over its reverse, turned back, on the feature axis. |
| Layers feed the next | A two-layer gated recurrent stack equals the first layer's answer fed to the second. |
| Stacked recurrence has the right slopes | Two-layer bidirectional stacks, for both cell kinds, agree with central differences. |

## Refusals

`refusals` runs nine calls that must be refused. A call that is accepted is listed as a failure.

| Call | Refusal |
| ---- | ------- |
| Three input channels in two groups | Refused. |
| Three output channels in two groups | Refused. |
| No groups | Refused. |
| One extent for two spatial axes | Refused with `ShapeMismatch`. |
| An empty answer shape | Refused. |
| A grid whose width does not match the input | Refused with `ShapeMismatch`. |
| No recurrent layers | Refused. |
| A dropout rate of one | Refused. |
| An undefined dropout rate | Refused. |

## Rules

The rules are built by `Rules.schema` over the `FeatureFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `unseen` | `unseen` | Every claim is seen. |
| `accepted` | `accepted` | Every argument outside the domain is refused. |

## Diagnostic

Each unseen claim and each accepted refusal is written to the error stream as one line that names the claim or the call. A claim that fails outright reports its failure message.

## Scope

- Grouped convolution and its parts are in [[src/Kit/Nn/Layers/Conv]], and the functional convolution in [[src/Kit/Nn/Layers/FunctionalSurface]].
- Rounded pooling is in [[src/Kit/Nn/Layers/Pool]] and [[src/Kit/Nn/Layers/Patches]].
- Resizing and sampling are in [[src/Kit/Nn/Layers/Resample]].
- Stacked and bidirectional recurrence is in [[src/Kit/Nn/Recurrent/Stack]], over the cells of [[src/Kit/Nn/Recurrent/Recurrent]].

## Grill Log

- **Q:** Why check grouped convolution against plain convolutions over channel halves?
  **A:** The groups are defined as independent convolutions over their own channels, so the joined plain results are the exact reference. _Rationale:_ the claim is that each group convolves apart. **RESOLVED**
- **Q:** Why is the bidirectional claim checked against a forward cell and a reversed cell?
  **A:** The stack defines its backward direction as a cell over the reversed sequence, turned back. Building that same composition from the cell modules tests the stack's wiring. _Rationale:_ the claim is that two ways are two cells. **RESOLVED**
- **Q:** Why do the resize and grid values come from independent numbers, while the layer claims use central differences?
  **A:** The resize and grid rules have closed forms that can be written out, so the values are checked against them. Slopes have no closed form here, so the central difference is the reference. _Rationale:_ each claim uses the reference it can state exactly. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Layers/Resample]]
- [[src/Kit/Nn/Recurrent/Stack]]
