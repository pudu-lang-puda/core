---
type: module
path: "@root/tools/Dag/Output/Report.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, tool, dependency-gate, output, report]
aliases: [Dag.Output.Report, gate renderer]
---

# Dag.Output.Report

> /** @Tools.Dag.Output.Report — renders a judged graph as readable diagnostics and as machine-readable JSON */

## Purpose

Turns a judged `Report` into text. It renders the diagnostic lines the `check` command prints, and the machine-readable graph that the `graph` command prints. It does not decide anything; every line states a finding or a fact the analysis already holds.

## Interface

### Signatures

```pudu
export fn lines(report: &Report) -> Array[Str]
export fn json(manifest: &Manifest, report: &Report) -> Str
export fn joined(items: &Array[Str], separator: Str) -> Str
```

`lines` writes one block per finding (severity and code, the message, one indented line per origin, and the standing remedy), then a summary line with unit, edge, error, and warning counts, then the build order on a final line. `json` writes the units with layer and status, every edge with its category key and origin, the components, the order, and the findings, pretty-printed. `joined` is the shared text join used for the order line.

### Governance

- Severity label comes from the finding's severity: `error` for fatal, `warning` for advisory.
- Each finding's code and remedy are read from the domain table; the renderer never writes a remedy of its own.
- The JSON document is the stable machine interface of the gate; its keys (`units`, `edges`, `components`, `order`, `findings`) and the finding fields are read by tooling and must not be renamed without a change record.
- Output is produced as lines or as one document; the entry is the only writer.

### Linkage

- **Requires:** `Std.Json` (standard library); [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`) for `Report`; [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`) for the finding and category tables; [[tools/Dag/Input/Manifest]] (`@root/wiki/tools/Dag/Input/Manifest.md`) for `Manifest`.
- **Consumed by:** [[tools/Dag]] (`@root/wiki/tools/Dag.md`) for the `check` and `graph` commands.

## Algorithm

`lines`:

1. For each finding, take its code and remedy from the domain table and its severity label from `isFatal`.
2. Emit the header line `label[code] message`, then one indented origin line per origin, prefixed with a pointer marker, then the `help` line with the remedy.
3. Count fatal findings; the advisory count is the rest.
4. Emit the summary line with the unit count, edge count, error count, and warning count.
5. Emit the build order joined by a separator.

`json`:

1. Build one object per unit with name, module, layer, status, and summary.
2. Build one object per edge with from, to, category key, and origin.
3. Build one object per finding with code, fatal flag, message, unit list, and origin list.
4. Assemble the top-level object with units, edges, components, order, and findings, and encode it pretty-printed.

## Negative Logic (Prohibited Paths)

- Do not compute a verdict here; the exit status is decided by the analysis.
- Do not rename JSON keys or reorder the top-level object without updating the consuming tools.
- Do not print a finding without its remedy; a line that names a problem must name a fix.
- Do not write to the file system.

## Edge Cases

- A report with no findings prints only the summary and the build order.
- A unit with no edges still appears in the units array.
- An empty build order (every unit in a cycle) prints an empty order line.
- The summary counts advisory findings as warnings even when the gate passes.

## Depth

Shallow. The renderer is a loop over findings and two document builders. Its value is that the text and the JSON read from one table and one report, so the two outputs cannot disagree about a code or a remedy.

## Grill Log

- **Q:** Should the diagnostic text name the remedy on every finding?
  **A:** Yes. Each finding prints its remedy from the table on its own help line. _Rationale:_ a developer who hits a fatal code should see the fix without opening this page. _Rejected:_ a remedy only in documentation (the message would be a dead end when read alone).
- **Q:** Why is the JSON form part of the gate rather than a separate tool?
  **A:** Other tooling reads the same graph the operator reads; a second graph builder would disagree on edge origins. _Rationale:_ one judgement, two renderings. _Rejected:_ a second exporter (duplicates the edge set).
- **Q:** Should `graph` exit non-zero when findings exist?
  **A:** No; it is a query and reports the graph as it stands. _Rationale:_ see the entry module's decision on query commands. _Rejected:_ failing the graph dump on findings.
- **Q:** Should the order line show units in cycles?
  **A:** No. They are missing from the order because they have no valid position, and the findings already name them. _Rationale:_ an invented position would look valid. _Rejected:_ appending them at the end.

## Variants

- A machine format other than JSON: rejected for now; the JSON document is already structured and the consuming tools read it directly.
- Colored output: rejected; the lines must stay readable in logs and in captured output.

## Referenced by

[[tools/Dag]] (sole caller)
