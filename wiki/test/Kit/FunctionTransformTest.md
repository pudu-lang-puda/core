---
type: test
path: "@root/test/Kit/FunctionTransformTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, nn, vmap, per-sample, gradients]
---

# FunctionTransformTest

Qualification suite for function transforms. A function mapped over any axis of several tensors must match the batched product, and the gradients of each sample must be kept apart and average to the batch gradient. The file holds one suite, `FunctionTransform`, with one test case, "functions are mapped and differentiated per sample". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name and a boolean that is true when the claim holds. A claim that fails outright is reported with its failure message. Settings that cannot work are refused, and a call that is accepted is listed as a failure.

## Claims

| Claim | Checks |
| ----- | ------ |
| A mapped product is the batched product | Mapping a matrix product over the leading axis of two stacks gives the batched matrix product. |
| Any axis is mapped and joined | A shared input is passed whole, a last axis is mapped, and the answers are joined on a new middle axis. |
| Sample gradients average to the batch gradient | The mean of the per-sample gradients equals the gradient of the whole batch. |
| A sample stands alone | The gradients of the first rows are the same in a batch of five as in a batch of one, and the worker count changes neither the losses nor the gradients. |

## Rules

The rules are built by `Rules.schema` over the `TransformFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `broken` | `broken` | Every claim about function transforms holds. |
| `accepted` | `accepted` | Every setting that cannot work is refused. |

## Diagnostic

A claim that does not hold is written as `not so:` followed by its name. A claim that fails outright is written with its name and failure message. An accepted setting is written with the name of the call.

## Scope

- The mapping is in [[src/Kit/Tensor/Ops/Mapping]].
- The per-sample gradients are in [[src/Kit/Nn/Modules/PerSample]].
- The replicas that the batch comparison relies on are in `Kit.Distributed.Parallel.Replicas`.

## Grill Log

- **Q:** Why compare a single changed row to the other rows' gradients?
  **A:** Independence is the property the module claims, so a changed neighbour must leave each gradient exactly where it was. _Rationale:_ the claim is structural, and only a perturbation shows it. _Rejected:_ comparing one unchanged batch. **RESOLVED**
- **Q:** Why check the average of sample gradients against the batch gradient?
  **A:** For a mean loss the two must agree, so the check ties the per-sample path to the batch path. _Rationale:_ two independent paths must meet. _Rejected:_ checking each sample against a fixed value. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Ops/Mapping]]
- [[src/Kit/Nn/Modules/PerSample]]
