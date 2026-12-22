---
type: test
path: "@root/test/Kit/GraphPlanTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, compute, graph, fusion, memory]
---

# GraphPlanTest

> `@Test.Kit.GraphPlanTest`: fusion keeps every value that another group reads, and the peak follows the values that are live.

## Principle

The suite compiles small graphs and checks the fused groups and the peak buffer bytes. A chain of single-reader elementwise nodes fuses into one group and stores only its last value. A value with two readers is stored, so the graph has three groups. A chain of four matrix products releases each buffer after its only reader, so the peak is two buffers. A node that reads one value twice still counts as one reader and fuses. Three outputs without readers all stay live, so their peak is their sum. An empty graph has a peak of 0. The helper `planSchema` builds the rules over the `PlanFacts` record.

## Cases

| Unit | Function | Case | Expected |
| ---- | -------- | ---- | -------- |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | A chain of single-reader elementwise nodes. | One group, and a stored value of 10 bytes. |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | A value with two readers. | Groups `[0]`, `[1]`, `[2]` and a peak of 30. |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | Four matrix products in a row. | A peak of two buffers, 200 bytes. |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | A node that reads one value twice. | It still fuses with that value into one group. |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | Three outputs without readers. | All stay live, so the peak is 23. |
| [[src/Kit/Compute/Graph/Plan]] | `compile` | An empty graph. | A peak of 0. |

## Rules

The rules are built by `Rules.schema` over the `PlanFacts` record. The suite passes when every rule holds.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `chain` | `chain` | The groups are `[[0, 1, 2]]` and the peak is 10. |
| `shared` | `shared` | The groups are `[[0], [1], [2]]` and the peak is 30. |
| `sequence` | `sequence` | The peak of four matrix products is 200. |
| `twice` | `twice` | The groups are `[[0, 1]]`. |
| `outputs` | `outputs` | The peak of three unread outputs is 23. |
| `empty` | `empty` | The peak of an empty graph is 0. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Compute/Graph/Plan]]
