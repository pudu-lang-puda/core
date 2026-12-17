---
type: module
path: "@root/tools/Dag/Input/Scan.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, tool, dependency-gate, input, scan]
aliases: [Dag.Input.Scan, source scanner]
---

# Dag.Input.Scan

> /** @Tools.Dag.Input.Scan — finds source files and reads each one's module declaration and import lines */

## Purpose

Finds the `.pudu` source files under the source root and reads two facts from each: the module it declares and the import lines it contains, each with its line number. Those facts are the observed edges of the graph. The scanner does not parse Pudu; it reads the declaration and import keywords at the start of trimmed lines, which is enough because the gate judges module paths, not expressions.

## Interface

### Signatures

```pudu
export fn sources(directory: Str) -> Array[Str]
export fn read(path: Str, text: Str) -> Option[Source]
```

`sources` returns every `.pudu` path in sorted order, descending into directories (any path segment without a dot is treated as a directory). `read` returns `None` when the text declares no module, which the caller reports as unreadable.

### Governance

- Only files with the `.pudu` suffix are sources; other files are ignored.
- The module name is the first word after `module`, ending at a space or an opening brace.
- Each import line contributes its first word and its 1-based line number; line numbers are the origins the diagnostics cite.
- The scanner reads the text it is given and never touches the file system except through the listing call in `sources`.

### Linkage

- **Requires:** `Std.Io` (standard library); [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`) for the `Source` type.
- **Consumed by:** [[tools/Dag]] (`@root/wiki/tools/Dag.md`) only.

## Algorithm

1. `sources`: list the entries of the directory, sorted by path. A `.pudu` entry is kept; an entry with no dot in its name is descended into recursively; anything else is skipped. A listing error yields an empty list.
2. `read`: split the text into lines. Track the 1-based line number. A trimmed line starting with `module ` sets the declared name; a trimmed line starting with `import ` appends its first word and line number.
3. If no module was declared, return `None`. Otherwise return the `Source` with its path, declared name, and imports.
4. `firstWord` reads letters until a space or an opening brace, so `import Std.Io as Io` yields `Std.Io` and `import Dag.Checks.Analysis {Report}` yields `Dag.Checks.Analysis`.

## Negative Logic (Prohibited Paths)

- Do not parse Pudu expressions here; only the module and import keywords are read.
- Do not follow symbolic links or leave the source root; the caller passes the one root.
- Do not treat an `import` inside a comment as an edge without a stronger rule. Current behavior does not strip comments, and a commented import line is still read; keep fixtures free of commented imports until the scanner is hardened.
- Do not change the sorting; the diagnostic order depends on it.

## Edge Cases

- A directory name containing a dot is treated as a file and skipped; the source tree should keep dots out of folder names.
- A file that does not read or declares no module is passed back as unreadable by the caller, and does not fail the gate.
- A `module` line with no name yields an empty declaration and is treated as no module.
- Leading whitespace is removed before matching, so indented imports are read as normal imports.

## Depth

Shallow. The two functions are short and their behavior is mostly the keyword rule. The depth is low on purpose: the gate needs module and import lines, not a parser. Deletion test would move a few lines of keyword matching back into the entry, so the module earns its place mainly by isolating file system listing from the judgement.

## Grill Log

- **Q:** Why scan keywords instead of parsing Pudu?
  **A:** The gate judges which module imports which, and the module and import lines carry that completely. _Rationale:_ a full parser would be a second compiler to keep in step with the language. _Rejected:_ a Pudu parser inside the gate (duplicates the compiler's grammar and drifts with it).
- **Q:** Why is a directory recognized by the absence of a dot?
  **A:** A source entry is identified by its `.pudu` suffix; a folder entry is identified by having no dot in its name, which holds for every directory in this source tree. _Rationale:_ the listing call used here returns paths only, so the name is the only kind signal available to the scanner. _Rejected:_ asking the file system for entry kinds (the listing used here does not expose that).
- **Q:** Should a file with no module declaration fail the gate?
  **A:** No; it is reported as unreadable on standard error and the rest of the graph is judged. _Rationale:_ a stray non-module file must not block the gate. _Rejected:_ a finding under the unowned-module code (the file is not a module, so an unowned-module finding would be false).
- **Q:** Should import lines inside block comments be ignored?
  **A:** Not yet. Current behavior reads them. The rule is recorded as an open hardening item and fixtures avoid the case. _Rationale:_ a comment-aware scanner needs a lexer state that this keyword reader does not carry. _Rejected:_ stripping comments with a regular expression (fragile on nested and inline comments).

## Variants

- Scan through a manifest-listed file set instead of the directory walk: rejected; the walk finds unlisted modules, which is exactly what the unowned-module check needs.

## Referenced by

[[tools/Dag]] (sole caller)
