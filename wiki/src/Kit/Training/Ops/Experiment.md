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

> `@Kit.Training.Ops.Experiment`: Native coding primitives for experiment tracking (`ExperimentRun`), run comparison (`compareRuns`), hyperparameter optimization (`ucbSuggest`), and multi-task benchmark evaluation (`summarizeHarness`).

## Grill Log
- **Q:** How does `ucbSuggest` balance exploration and exploitation in hyperparameter search without external libraries?
  **A:** Evaluates candidate grid points against observed trial history using an inverse-distance kernel mean estimate plus an exploration bonus `beta * minDistance`, prioritizing untested or high-performing regions deterministically. **RESOLVED**
- **Q:** How does `compareRuns` support ablation studies?
  **A:** Computes the best metric for both `baseline` and `candidate`, returning the signed delta, relative improvement percentage, and winning `runId` so automated ablation suites can gate regressions deterministically. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[test/Kit/TrainingDevTest]] · [[examples/Project1ScratchLlm]]
