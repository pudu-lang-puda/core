---
type: test
path: "@root/test/Kit/GradientControlTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, autograd, hooks, checkpoint, custom-gradient]
---

# GradientControlTest

> `@Test.Kit.GradientControlTest`: qualification for hooks that run during the backward walk, checkpointed blocks, and custom backward rules, with success, failure, and regression cases.

## Contract

The suite runs three fact groups, each checked by a `Rules` schema: `hooks`, `blocks`, and `rules`. Each failing line names the case and the values that differ.

- **Success, hooks on leaves and intermediate variables:** a hook on a leaf runs once, after the walk, and changes the leaf gradient. A hook on an intermediate variable runs before its producing node is differentiated, so the change reaches the gradient of the leaf upstream of it. Hooks on both run in walk order, and the result matches the closed form of the composed scaling.
- **Failure, hook shape:** a hook that returns a gradient of another shape is refused with `ShapeMismatch`.
- **Success, checkpoint:** a checkpointed block of several operations records exactly one node on the forward tape. Its gradient equals the gradient of the plain block at the same point. A second derivative through the block matches the closed form when recording is on during backward.
- **Success, several inputs:** a checkpoint over two listed inputs answers one gradient per input, and each equals the plain gradient.
- **Failure, unlisted capture:** a block that reads a tracked variable without listing it in `inputs` is refused with `InvalidArgument` during the backward pass.
- **Success, custom rule:** `customBackward` with a rule that scales the output gradient gives the scaled gradient on the input. Its second derivative follows from the recorded rule.
- **Failure, custom rule shape:** a rule that answers a gradient count or shape other than the input's is refused with `ShapeMismatch`.

## Grill Log

- **Q:** Why check hook order with an intermediate variable and not only a leaf?
  **A:** A leaf hook runs after the walk and cannot show that a change reaches upstream gradients. Only an intermediate hook that runs before its producer shows the change propagating. **RESOLVED**
- **Q:** Why check the node count of a checkpoint and not only its gradient?
  **A:** A correct gradient can still keep every intermediate. The node count is the evidence that the forward pass stored one `Custom` node. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Autograd/Engine/Control]], [[src/Kit/Autograd/Engine/Backward]], [[src/Kit/Autograd/Graph/Tape]], [[src/Kit/Autograd/Rules/Backward]], [[test/Kit/AutogradTest]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Autograd/Engine/Control]]
- [[src/Kit/Autograd/Engine/Backward]]
- [[src/Kit/Autograd/Graph/Tape]]
- [[src/Kit/Autograd/Rules/Backward]]
