---
type: test
path: "@root/test/Kit/FailureStateTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, apps, research, failure, workflow, probability]
---

# FailureStateTest

> `@Test.Kit.FailureStateTest`: failures stay visible, finished workflows keep their state, and NaN probabilities are refused while valid ones are accepted.

## Principle

The suite runs a workflow whose executor fails and steps it again, runs a completed workflow through another step, and passes NaN and valid probability vectors to the three probability functions. A workflow passes only when its status and trace are unchanged after the extra step. A probability vector passes only when the NaN input is refused with `InvalidArgument` and the valid input returns a value. The helper `failureSchema` builds the rules over the `FailureFacts` record.

## Cases

| Unit | Function | Accepted | Refused |
| ---- | -------- | -------- | ------- |
| [[src/Kit/Apps/Agents/Orchestrator]] | `stepWorkflow` | A completed workflow stepped again equals its earlier value. | A workflow whose executor fails is `Failed` and stays `Failed` with an unchanged trace when stepped again. |
| [[src/Kit/Research/Probabilistic/Distributions]] | `bernoulliSample`, `categoricalEntropy`, `categoricalSample` | Valid probabilities return a value; the entropy of two equal halves is ln 2. | A probability vector containing NaN returns `InvalidArgument`. |

## Rules

The rules are built by `Rules.schema` over the `FailureFacts` record. The suite passes when every rule holds.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `failed` | `failedStays` | The failed workflow is still `Failed` and equal to its earlier value after another step. |
| `completed` | `completedStays` | The completed workflow is still `Completed` and equal to its earlier value after another step. |
| `nan` | `nanRefusals` | Each of the three functions refuses NaN probabilities, and the list of acceptances is empty. |
| `valid` | `validAccepted` | Valid probabilities are accepted and the entropy of two equal halves is ln 2. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Apps/Agents/Orchestrator]]
- [[src/Kit/Research/Probabilistic/Distributions]]
