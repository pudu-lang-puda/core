---
type: module
path: "@root/src/Kit/Interop/Onnx/SchemaParser.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, schema-parser, graph-ir]
---

# SchemaParser (Interop)

> `@Kit.Interop.Onnx.SchemaParser`: portable operator schema parsing (`ParsedSchema`, `parseSchema`), computation-graph IR text parsing and import (`IrModule`, `parseIr`, `importIrModule`, `importIrModuleFromBuffer`), type-annotation comment parsing and merging (`TypeComment`, `parseTypeComment`, `mergeTypeFromTypeComment`), and model-dump inspection (`ModelDumpInfo`, `getInlineSkeleton`, `getModelInfo`).

## Design

- **Operator schema parsing:** `parseSchema` parses portable operator signatures of the form `ns::op.overload(Tensor a, int b=0) -> Tensor` or multi-return tuples `-> (Tensor, int)` using depth-aware top-level delimiter scanning so nested type brackets and parentheses remain intact.
- **Computation-graph IR parsing and import:** `parseIr` parses text-form portable computation graphs (`graph name(%x : Tensor): ... return (%y)`) into `IrModule` with declared inputs, outputs, node count, and original source text. `importIrModule` reads from disk via `Std.Io.read` and delegates to `parseIr`; `importIrModuleFromBuffer` validates non-empty in-memory text and delegates to `parseIr`.
- **Type-annotation comments:** `parseTypeComment` extracts argument and return type annotations from `# type: (T1, T2) -> R` comments. `mergeTypeFromTypeComment` checks parameter arity against a `ParsedSchema` and refines argument and return types without discarding existing concrete types when placeholders (`Any`, `...`) appear.
- **Model-dump inspection:** `getInlineSkeleton` renders a deterministic single-line structural summary of a `GraphSpec` using a `const` `OP_NAMES` factory table over `Graph.OpType`. `getModelInfo` validates the graph via `Graph.validateGraph` at the boundary before returning `ModelDumpInfo`.

## Grill Log

- **Q:** How should nested generic or tuple types inside operator schemas and type comments be split?
  **A:** Use a depth-aware top-level scanner that tracks `(...)`, `[...]`, and `<...>` nesting so commas, arrows, and default-value `=` separators inside nested types are never mis-split. _Rationale:_ avoids fragile naive `.split(",")` corruption on composite types like `Tuple[Tensor, int]`. _Rejected:_ naive flat delimiter splitting. **RESOLVED**
- **Q:** Should `getModelInfo` accept invalid `GraphSpec` values or enforce graph validity?
  **A:** Enforce `Graph.validateGraph(graph)?` at the boundary and return `Result[ModelDumpInfo, KitError]`, while keeping `getInlineSkeleton` total for lightweight rendering. _Rationale:_ aligns with repository validation contracts that refuse corrupt artifacts at boundaries. _Rejected:_ silently reporting metadata for dangling graphs. **RESOLVED**
- **Q:** How should `OpType` names be formatted in `getInlineSkeleton`?
  **A:** Dispatch through a module-level `const OP_NAMES: Map[OpType, Str]` factory table rather than a `match` chain. _Rationale:_ complies with the `Kind` factory-table law in `AGENTS.md`. _Rejected:_ per-call `match` expression. **RESOLVED**

## Referenced by

- [[src/Kit/Interop/Onnx/Graph|Graph]]
