---
type: module
unit: nn
tier: Modules
source: src/Kit/Nn/Modules/Containers.pudu
---

# `Kit.Nn.Modules.Containers`

Immutable ordered and keyed containers for modules and parameter tensors (`ModuleList`, `ModuleDict`, `ParameterList`, `ParameterDict`), plus variable-length sequence packing and unpacking (`PackedSequence`).

## Exports

- `ModuleList` (`moduleList`, `appendModule`, `moduleAt`, `moduleCount`)
- `ModuleDict` (`moduleDict`, `putModule`, `getModule`, `moduleKeys`)
- `ParameterList` (`parameterList`, `appendParam`, `paramAt`, `paramCount`)
- `ParameterDict` (`parameterDict`, `putParam`, `getParam`, `paramKeys`)
- `PackedSequence` (`packSequence`, `packPaddedSequence`, `padPackedSequence`, `unpackSequence`)

## Grill Log

- **Q**: Why keep `order: Array[Str]` alongside `entries: Map[Str, ...]` in `ModuleDict` and `ParameterDict`?
  **A**: Preserves deterministic insertion order when iterating keys without mutating existing entries on replacement. **RESOLVED**
- **Q**: Why store `sortedIndices` and `unsortedIndices` on `PackedSequence`?
  **A**: Allows `packSequence` and `packPaddedSequence` to accept unsorted batches when `enforceSorted` is `false` while restoring original batch order in `padPackedSequence` and `unpackSequence`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
