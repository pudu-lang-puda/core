---
type: moc
path: "@root/src/Kit/Optim"
tags: [moc, optim]
---

# Optim unit

The optimization unit is layered in four tiers, lowest first: Schedule, Clipping, Groups, Engine. A module imports only from its own tier or a lower one. Optimizers are pure functions over parameter stores, gradient stores, and state values; algorithms dispatch through const tables keyed by a closed kind enum.

## Schedule

- [[Schedule/Rates]]: learning-rate plans and the kind-keyed curve table.

## Clipping

- [[Clipping/Gradients]]: global-norm, per-tensor-norm, and value clipping over gradient stores.

## Groups

- [[Groups/Parameters]]: hyperparameters, parameter groups, validation, and name assignment.

## Engine

- [[Engine/Optimizers]]: the closed algorithm set, metadata and update tables, slots, state, and the functional step.
