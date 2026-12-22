---
type: test
path: "@root/test/Kit/PipelineScheduleTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, distributed, pipeline-parallel, schedule]
---

# PipelineScheduleTest

> `@Test.Kit.PipelineScheduleTest`: the 1F1B pipeline schedule runs every step once, in dependency order, and keeps each stage's waiting activations within its bound.

## Principle

The suite generates the schedule from `schedule1F1B` for every pair of 1 to 4 stages and 1 to 6 micro-batches. For each schedule it checks three facts. Every forward and backward step of every stage appears exactly once. Every step appears after the steps it needs. At every clock tick, the forward activations of a stage that wait for their backward step never exceed `numStages - s`. Zero stages or zero micro-batches are refused with `InvalidArgument`. The helper `scheduleSchema` builds the rules over the `ScheduleFacts` record.

## Cases

| Unit | Function | Case | Expected |
| ---- | -------- | ---- | -------- |
| [[src/Kit/Distributed/Parallel/Sharding]] | `schedule1F1B` | 1 to 4 stages and 1 to 6 micro-batches. | Each step appears exactly once. |
| [[src/Kit/Distributed/Parallel/Sharding]] | `schedule1F1B` | The same grid. | Each step follows the steps it needs. |
| [[src/Kit/Distributed/Parallel/Sharding]] | `schedule1F1B` | The same grid. | No stage holds more than `numStages - s` waiting activations. |
| [[src/Kit/Distributed/Parallel/Sharding]] | `schedule1F1B` | Zero stages or zero micro-batches. | Refused with `InvalidArgument`. |

## Rules

The rules are built by `Rules.schema` over the `ScheduleFacts` record. The suite passes when every rule holds.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `once` | `exactlyOnce` | Every forward and backward step of every configuration appears exactly once. |
| `order` | `dependenciesMet` | Every step appears after the steps it needs. |
| `bound` | `activationBound` | No stage holds more than `numStages - s` waiting forward activations at any tick. |
| `counts` | `countsRefused` | Counts below one are refused with `InvalidArgument`. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Distributed/Parallel/Sharding]]
