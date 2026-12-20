---
type: subsystem
layer: 5
units: [nn, optim]
tags: [subsystem, neural, optim]
aliases: [Layer 5, Neural Primitives Layer]
---

# Neural primitives

Layer 5. Two units: `Kit.Nn` supplies initialization, parameter stores, losses, module composition, layers, attention, and recurrent blocks; `Kit.Optim` supplies schedules, gradient clipping, parameter groups, and the optimizer engine. `optim` requires `nn` because its steps and clipping consume the parameter and gradient `Store`, and it declares the `PuduLangValidator` external package for its validation providers; `nn` does not import `optim`.

## Units

| Unit | Module | Responsibility |
| --- | --- | --- |
| nn | `Kit.Nn` | Named parameter stores with freezing and bindings, seeded initialization, module lifecycle and composition, layers, losses, attention, LSTM and GRU. |
| optim | `Kit.Optim` | Learning-rate schedules, gradient clipping, parameter groups and assignment, weight decay, and ten optimizer algorithms. |

## Nn tiers

Init, State, Losses, Modules, Layers, Attention, Recurrent, lowest first. Init holds seeded schemes; State holds the named parameter store, bindings, gradients, load, and merge; Losses holds regression, classification, sequence, and metric loss functions; Modules holds the pass lifecycle and composition; Layers holds dense, embedding, patch geometry, convolution, pooling, activations, dropout, and normalization; Attention holds multi-head attention and the transformer block; Recurrent holds LSTM and GRU. Modules thread a pass containing the tape, bound variables, prefix, training flag, random stream, and a store of pending buffer updates. Layer forward functions look up parameters by `prefix + localName`.

## Optim tiers

Schedule, Clipping, Groups, Engine, lowest first. Schedule holds learning-rate plans and the kind-keyed curve table; Clipping holds global-norm, per-tensor-norm, and value clipping; Groups holds hyperparameters, parameter groups, validation, and prefix assignment; Engine owns the `Algorithm` enum, its const metadata and update-rule tables, optimizer state slots, and the functional step. `Plan`, `Clip`, `Hyper`, and `Config` implement `HasValidator`; `Array[Group]` validation uses the explicit schema through Provider `run`.

## Key pages

- [[src/Kit/Nn/_MOC|Nn MOC]]
- [[src/Kit/Optim/_MOC|Optim MOC]]

## Referenced by

- [[subsystems/_MOC]]
- [[architecture/LAYERS]]
- [[subsystems/Differentiation]]
