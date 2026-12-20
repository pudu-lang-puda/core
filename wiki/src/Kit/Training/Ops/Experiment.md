---
type: module
path: "@root/src/Kit/Training/Ops/Experiment.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, experiment, hpo, eval-harness]
---

# Experiment (Training)

> `@Kit.Training.Ops.Experiment`: Native coding primitives for experiment tracking (`ExperimentRun`), hyperparameter optimization (`randomSuggest`, `gridSuggest`, `ucbSuggest`), and multi-task benchmark evaluation (`evaluateHarness`).

## Grill Log
- **Q:** How does `ucbSuggest` balance exploration and exploitation in hyperparameter search without external libraries?
  **A:** Evaluates candidate grid points against observed trial history using an inverse-distance kernel mean estimate plus an exploration bonus `beta * minDistance`, prioritizing untested or high-performing regions deterministically. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[examples/Project1ScratchLlm]]
