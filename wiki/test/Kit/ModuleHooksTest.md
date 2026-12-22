---
type: test
path: "@root/test/Kit/ModuleHooksTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, nn, hooks, optim, schedules, training]
---

# ModuleHooksTest

> `@Test.Kit.ModuleHooksTest`: qualification for module hooks that change values and gradients, hook removal, shape refusal, registration hooks, learning-rate schedules over parameter groups, zero rates, and restored group rates, with success and failure cases.

## Contract

The suite runs four fact groups, each checked by a `Rules` schema: `forward`, `gradient`, `registration`, and `schedule`. Each failing line names the case and the values that differ.

- **Success, forward hooks:** a forward pre hook changes the input and a forward hook changes the output of the module returned by `hooked`. Each hook runs once, in registration order, and sees the previous answer.
- **Success, full backward hooks:** a full backward pre hook changes the output gradient before the module is differentiated, and a full backward hook changes this module's contribution to its input gradient. The change reaches the gradient of an upstream leaf.
- **Success, removal:** `removeHook` removes the hook named by its handle and leaves the other hooks of that kind in their order.
- **Failure, shape:** a gradient hook that returns a gradient of another shape is refused with `ShapeMismatch`.
- **Success, untracked input:** a module whose input is untracked runs none of its gradient hooks, and the forward result is unchanged.
- **Success, registration hooks:** `registerParameter` and `registerBuffer` run their hooks on the name and tensor, then insert the tensor. A buffer is frozen.
- **Success, schedules over groups:** `Optimizers.withRate` scales every parameter group by the same factor as the base rate, so each group keeps its ratio. A training step takes its config from it.
- **Failure, groups with a zero base rate:** `withRate` refuses groups when the base rate is zero, because no ratio exists.
- **Success, zero rate:** a step at rate zero leaves every parameter unchanged.
- **Success, restored group rates:** `loadStateDict` restores each group's rate from `groupRates`, and `schedulerStep` with the same base config never drifts across calls.

## Grill Log

- **Q:** Why check the untracked-input case? **A:** No gradient flows through an untracked input, so a hook that ran there would be silently ignored. The case shows that the hooks do not run at all. **RESOLVED**
- **Q:** Why check that repeated `schedulerStep` calls with one base config give the same rates as one call? **A:** Rates that drift across calls would look correct for one step and fail over a schedule. **RESOLVED**
- **Q:** Why check the zero-rate step against the parameters, not only the rate? **A:** A zero rate is valid, and the proof is that the parameters do not move. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Nn/Modules/Hooks]], [[src/Kit/Optim/Engine/Optimizers]], [[src/Kit/Optim/Engine/FunctionalOptim]], [[src/Kit/Training/Engine/Trainer]], [[src/Kit/Optim/Groups/Parameters]], [[src/Kit/Autograd/Engine/Backward]], [[test/Kit/GradientControlTest]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Nn/Modules/Hooks]]
- [[src/Kit/Optim/Engine/Optimizers]]
- [[src/Kit/Optim/Engine/FunctionalOptim]]
- [[src/Kit/Training/Engine/Trainer]]
- [[src/Kit/Optim/Groups/Parameters]]
