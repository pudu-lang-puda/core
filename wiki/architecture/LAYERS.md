---
type: architecture
tags: [architecture, layers, gate]
aliases: [Layer Map, Dependency Layers]
---

# Layers

The package is ordered into sixteen layers, numbered 0 to 15. The table is read from `units.toml`; the manifest is the source of truth and this page must match it in the same change.

A unit may depend only on units of a lower layer. Layer 3 is isolated: its units do not depend on each other, and they meet only through the runtime that holds them. Layer 15 is the entry.

## The sixteen layers

| Rank | Layer | Units | Status | Tiers |
| --- | --- | --- | --- | --- |
| 0 | Foundation | [[subsystems/Foundation|core]] (`Kit.Core`), random (`Kit.Random`), metrics (`Kit.Metrics`) | active | core: Functions, Constants, Errors, Validation, Types, Platform, Numeric. random: Sources. metrics: Accounting. |
| 1 | Numerical primitives | tensor (`Kit.Tensor`) | active | Storage, Layout, Construct, Ops, Compose, Sparse |
| 2 | Execution abstractions | compute (`Kit.Compute`) | active | Contracts, Graph, Memory, Dispatch |
| 3 | Hardware backends (isolated) | compute-cpu (`Kit.Cpu`), compute-metal (`Kit.Metal`) | active | cpu: Constants, Config, Backend. metal: Config, Shaders, Backend. |
| 4 | Differentiation | autograd (`Kit.Autograd`) | active | Graph, Ops, Rules, Engine, Composite, Check |
| 5 | Neural primitives | nn (`Kit.Nn`), optim (`Kit.Optim`) | active | nn: Init, State, Losses, Modules, Layers, Attention, Recurrent. optim: Schedule, Clipping, Groups, Engine. |
| 6 | Data | tokenizers (`Kit.Tokenizers`), data (`Kit.Data`) | active | tokenizers: Text, Models, Schemas, Pipeline. data: Formats, Table, Schemas, Loader. |
| 7 | Model infrastructure | safetensors (`Kit.Safetensors`), quantization (`Kit.Quantization`), models (`Kit.Models`), classical (`Kit.Classical`, active) | active | safetensors: Format, Schemas, Codec. quantization: Schemes, Schemas, Engine. models: Config, Schemas, Registry, Checkpoint. classical: Data, Prepare, Linear, Trees, Geometry, Selection. |
| 8 | Training | training (`Kit.Training`) | active | Config, Schemas, Precision, Metrics, Callbacks, Engine, Ops |
| 9 | Architectures | arch (`Kit.Arch`) | active | Blocks, Language, Modalities |
| 10 | Inference | inference (`Kit.Inference`) | active | Config, Schemas, Sampling, Cache, Batching, Engine, Serving |
| 11 | Fine-tuning | peft (`Kit.Peft`) | active | Config, Schemas, Adapters |
| 12 | Distributed computing | distributed (`Kit.Distributed`) | active | Config, Schemas, Collectives, Process, Parallel |
| 13 | Interoperability | interop (`Kit.Interop`) | active | Gguf, Onnx, Schemas, Bundle |
| 14 | Applications | apps (`Kit.Apps`), serving (`Kit.Serving`, active) | active | apps: Retrieval, Pipelines, Agents. serving: Config, Schemas, Protocol, Models, Answers, Http. |
| 15 | Entry | entry (`Kit`) | active | facade only |

Layer names are the subsystem names in [[subsystems/_MOC]]. The "Foundation" subsystem is layer 0; "Numerical primitives" is layer 1; "Execution abstractions" is layer 2; "Hardware backends" is layer 3; "Entry" is layer 15.

## Units in detail

| Unit | Module prefix | Requires | External | Platform | Summary |
| --- | --- | --- | --- | --- | --- |
| core | `Kit.Core` | none | PuduLangValidator | any | Errors, dtypes, shapes, devices, precision, versions, validation rules |
| random | `Kit.Random` | core | none | any | Seeded, reproducible random streams |
| metrics | `Kit.Metrics` | core | none | any | Counters, memory accounting by category, trace events |
| tensor | `Kit.Tensor` | core, random | none | any | Strided tensors, views, broadcasting, reference kernels |
| compute | `Kit.Compute` | core, tensor | none | any | Backend contract, capability negotiation, backend registry |
| compute-cpu | `Kit.Cpu` | core, tensor, compute | PuduLangValidator | any | Native CPU backend over packed binary64 lanes |
| compute-metal | `Kit.Metal` | core, tensor, compute | none | macos | Apple GPU backend (planned) |
| autograd | `Kit.Autograd` | core, tensor | none | any | Tape-recorded reverse-mode differentiation, differentiated to any order, with gradient checking |
| nn | `Kit.Nn` | core, tensor, autograd, random | none | any | Modules, layers, parameters, state dictionaries, losses, attention, recurrence |
| optim | `Kit.Optim` | core, tensor, nn | PuduLangValidator | any | Optimizers, parameter groups, schedulers, gradient clipping |
| tokenizers | `Kit.Tokenizers` | core | none | any | Byte-level BPE, WordPiece, Unigram (planned) |
| safetensors | `Kit.Safetensors` | core, tensor | none | any | Bounded, validated headers for reading and writing (planned) |
| classical | `Kit.Classical` | core, random, tensor | none | any | Estimators for tables of numbers: linear models, trees and their ensembles, neighbours, clusters, components, naive Bayes, and model selection |
| serving | `Kit.Serving` | core, tensor, nn, tokenizers, models, inference, peft | none | any | Serving over HTTP: checked requests, one generation at a time, server-sent streams, and adapters merged into a copy of the weights |
| entry | `Kit` | core, compute, compute-cpu | none | any | Version, default runtime, capability report |

## Category kinds

The manifest keeps dependency categories apart so that an edge is always justified by its kind.

| Kind | Meaning | Where declared |
| --- | --- | --- |
| `requires` | Needed always, at run time. | Every unit. |
| `optional` | Needed only behind a feature. | Reserved; no unit uses it yet. |
| `dev` | Needed only by development tooling. | Reserved. |
| `test` | Needed only by the test suites. | Reserved. |
| `build` | Needed only at build time. | Reserved. |
| `platform` | Needed only on one operating system. | `compute-metal` declares `macos`. |
| `backend` | Needed only for one accelerator family. | Reserved for accelerator units. |
| `external` | A package root from the dependency list in `pudu.toml`, not a unit. | `core`, `compute-cpu`, and `optim` declare `PuduLangValidator`. |

An undeclared import is a finding, and so is a declared edge that no import uses.

## Findings of the dependency gate

The gate `pudu run tools/Dag.pudu check` builds the graph from `units.toml` and from the import lines under `src/`. Each finding has a stable code, a severity, and a standing remedy. The table is the one in the gate's own finding table.

| Code | Finding | Severity | Standing remedy |
| --- | --- | --- | --- |
| DAG001 | Cycle between units | Fatal | Move the shared contract into a lower unit both can depend on, or invert the dependency through a trait the lower unit owns. |
| DAG002 | A unit depends on itself | Fatal | Remove the unit from its own dependency list. |
| DAG003 | Dependency on an unknown unit | Fatal | Declare the unit in `units.toml` or correct the name. |
| DAG004 | Import without a declared dependency | Fatal | Declare the dependency in `units.toml` under the category that justifies it. |
| DAG005 | Layer violation | Fatal | Depend only on lower layers; lift the needed contract down or move the dependent unit up. |
| DAG006 | Access to another unit's internal module | Fatal | Import the owning unit's public module instead of its internal modules. |
| DAG007 | A planned unit has source | Fatal | Mark the unit active once its source exists. |
| DAG008 | External package root not declared | Fatal | List the package root under the unit's `external` array. |
| DAG009 | Module outside every declared unit prefix | Fatal | Place the module under a declared unit's module prefix. |
| DAG010 | Declared dependency never imported | Advisory | Drop the dependency or use it; declared edges should mirror real imports. |
| DAG011 | Invalid unit manifest entry | Fatal | Fix the unit entry so it satisfies the manifest rules. |
| DAG012 | Import across folder tiers | Fatal | Import only the same folder or a lower tier; move the shared piece down a tier. |
| DAG013 | Folder missing from the unit's tiers | Fatal | List the folder in the unit's `tiers` at the rank its imports justify. |

DAG000 is the fallback finding for a kind missing from the table; it is unreachable while the table is complete. The suite `tools/DagTest.pudu` exercises DAG001 to DAG007, DAG009, DAG011, DAG012, and DAG013 on fixtures.

## Referenced by

- [[00-INDEX]]
- [[architecture/_MOC]]
- [[architecture/LANGUAGE]]
- [[architecture/QUALITY]]
- [[decisions/ADR-0001-single-package-internal-units]]
- [[decisions/ADR-0003-folder-tiers]]
- [[subsystems/Dependency gate]]
- [[seams/Backend]]
- [[src/Kit/Classical/_MOC]]
