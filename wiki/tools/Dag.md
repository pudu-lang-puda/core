---
type: module
path: "@root/tools/Dag.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, tool, dependency-gate, entry]
aliases: [Dag, dependency gate entry]
---

# Dag (gate command entry)

> /** @Tools.Dag.Gate — builds the unit dependency graph from units.toml and the source tree, and judges it */

## Purpose

The command entry of the dependency gate. It reads the manifest `units.toml` and every `.pudu` file under `src/`, hands both to the analysis, and answers one of five commands: `check`, `graph`, `order`, `impact`, `requires`. It is the only module that touches the process environment and standard streams. It holds no graph logic; every judgement is delegated to [[tools/Dag/Checks/Analysis]] and every rendering to [[tools/Dag/Output/Report]].

## Interface

### Signatures

```pudu
const MANIFEST_PATH: Str = "units.toml"
const SOURCE_ROOT: Str = "src"

fn main() -> Int
```

`main` is the only declaration reachable from outside the module. It answers the process exit status: `0` when the command succeeded, `1` when the manifest is unreadable, the command is unknown, a `requires` call has no unit name, or `check` found a fatal finding. The private helpers `run`, `arguments`, `readSources`, `emit`, and `fail` are not exported.

### Governance

- The command name defaults to `check` when no argument is given.
- `check` is the only command whose exit status reflects findings; `graph`, `order`, `impact`, and `requires` exit `0` after printing whatever the graph yields, including an empty answer.
- Unreadable manifest is a hard stop (exit `1`, nothing else printed). Unreadable source files do not stop the run; they are named on standard error and the judgement continues without them.
- The module never mutates files. Its only writes are standard output and standard error.

### Linkage

- **Requires:** [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`), [[tools/Dag/Domain/Model]] (`@root/wiki/tools/Dag/Domain/Model.md`), [[tools/Dag/Input/Manifest]] (`@root/wiki/tools/Dag/Input/Manifest.md`), [[tools/Dag/Input/Scan]] (`@root/wiki/tools/Dag/Input/Scan.md`), [[tools/Dag/Output/Report]] (`@root/wiki/tools/Dag/Output/Report.md`). External: `Std.Env`, `Std.Io`.
- **Consumed by:** operators and continuous checks that invoke `pudu run tools/Dag.pudu <command>` from the package root. No Pudu module imports this file.

## Algorithm

1. Read the command name from argument zero; default to `check`.
2. Read `units.toml`. On failure, write the reason and exit `1`.
3. Parse the manifest with [[tools/Dag/Input/Manifest]]. A parse failure writes the reason and exits `1`.
4. Scan `src/` through [[tools/Dag/Input/Scan]]. Each file that cannot be read, or declares no module, is recorded as unreadable.
5. Judge the manifest and sources with `Analysis.analyze`.
6. Write each unreadable path to standard error as `unreadable module: <path>`. This does not change the verdict.
7. Dispatch on the command:
   - `graph` writes the JSON rendering and exits `0`.
   - `order` writes the build order, one unit per line, and exits `0`.
   - `impact` writes the units affected by the named changed units and exits `0`.
   - `requires` writes the requirements of the first argument and exits `0`, or exits `1` when no name was given.
   - `check` writes the diagnostic lines and exits `0` only when `Analysis.passed` holds.
8. Any other command name writes the list of valid commands to standard error and exits `1`.

## Negative Logic (Prohibited Paths)

- Do not compute graph facts here. Cycle, layer, tier, and order logic belongs in [[tools/Dag/Checks/Analysis]] and [[tools/Dag/Graph/Algorithms]].
- Do not turn unreadable source files into a passing or failing verdict by silently skipping them; they must stay visible on standard error.
- Do not read `units.toml` or `src/` from any path other than the two constants above without a new Grill Log decision.
- Do not add a command that writes files; the gate is read-only over the repository.

## Edge Cases

- No arguments: runs `check`.
- `impact` or `requires` with no following names: `impact` prints an empty list and exits `0`; `requires` without a name exits `1`.
- `requires` with a name that is not a unit: the analysis answers with the requirements of the unit at position zero of the manifest, because the lookup falls back to zero. See the Grill Log for the decision and its consequence.
- A source file with no `module` declaration is reported on standard error as an unreadable module, even though it was readable. The wording is inherited from the scanner.

## Depth

Shallow by design. The module is a dispatch table over five commands and two readers. Its deletion test is weak: removing it moves the command switch elsewhere without losing any judgement. The depth lives in the analysis and manifest modules.

## Grill Log

- **Q:** Should unreadable source files fail the gate?
  **A:** No. They are named on standard error and the judgement continues over the readable files. _Rationale:_ a single unreadable file should be visible without making the whole graph unjudgeable; the unit graph is still valid for what was read. _Rejected:_ failing the gate on any unreadable file (makes one editor swap file noisy and blocks partial checks).
- **Q:** Should `graph`, `order`, `impact`, and `requires` also exit non-zero when findings exist?
  **A:** No. Only `check` reflects findings in its exit status. _Rationale:_ the query commands answer questions about the graph; a finding is a verdict on the tree, and mixing the two would make the query commands unusable in scripts during a refactor. _Rejected:_ a uniform exit status across commands (hides query answers behind failures).
- **Q:** Where does the command name default come from?
  **A:** A missing argument runs `check`. _Rationale:_ the verdict is the common case and the safest one to run with no thought. _Rejected:_ printing usage and exiting non-zero (adds a step to the common path).
- **Q:** What happens to `requires` with an unknown unit name?
  **A:** RESOLVED: an unknown unit name is refused with a fatal error on standard error and a non-zero exit, decided in the analysis. This entry only relays that refusal. _Rationale:_ answering for the wrong unit silently is worse than refusing. _Rejected:_ adding a name check in this module (the set of units is only known after analysis).

## Variants

- A subcommand per tool (separate binaries for check and query): rejected, since all five commands share one parsed graph and one exit convention.
- A configuration file naming the manifest path: rejected, since the constants pin one package layout and the gate is run from the package root only.

## Referenced by

[[tools/DagTest]] does not import this module; the tests exercise the analysis directly. Operators invoke the command line. See [[tools/_MOC]].
