# Pudu AI Core Operating Contract

All agent work in this repository is governed by the vault at `wiki/`. The wiki is the shareable source of truth. Code and wiki change together in the same change.

Local private inputs stay ignored and are never staged, committed, quoted into pull requests, or exposed in generated artifacts: `fmcf.md`, `spec.md`, `.research/`, and the local workspace folders listed in `.gitignore`.

## Required re-anchor

Before acting, read:

1. `wiki/00-INDEX.md` and the relevant Maps of Content.
2. The active page under `wiki/handoffs/`, if one exists.
3. `wiki/grammar/pudu.md` before any Pudu source or test change.
4. `wiki/architecture/LAYERS.md` before any change to `units.toml`, a unit's dependencies, or a folder tier.
5. Every mirrored module page for the files in the assigned scope under `wiki/src/`.

No implementation file may be created or changed before its mirrored page exists under `wiki/src/` and contains a resolved Grill Log.

## Roles and ownership

- Architect decides units, layers, seams, and ADRs. The Architect records each role transition in the handoff page.
- Implementer writes code against an owned file list or a bounded responsibility.
- Forensic Guardian reviews wiki parity for every change. An implementer is never the sole reviewer of their own implementation.
- Concurrent agents hold non-overlapping file ownership. Shared contracts are coordinated through the vault and sequenced by the Architect.
- Preserve work that is not yours. Do not revert unrelated changes.

## Kinds and factory tables

- Every closed `Kind` sum type dispatches through a `const` factory table keyed by the enum, holding prebuilt values.
- Never write an if-ladder or a match chain that re-derives a kind's facts per call.

## Layers, folders, and tiers

- A unit is declared in `units.toml` with a layer, a module prefix, its `requires`, `external`, and `tiers`.
- Folders inside a unit are dependency tiers, listed lowest first. A module imports its own tier or a lower one.
- A unit that has no source is `status = "planned"`. Mark it `active` only in the change that adds its source.
- The dependency gate enforces all of this. A finding is never suppressed to pass the gate.

## Validation pattern

- Each unit exports `validateX` for inspection and enforces at its boundary to `KitError`.
- Rules are built with `schema` and `check` from `Kit.Core.Validation.Rules`.
- Failing values are refused. A validator never supplies a default.

## Quality

- Every feature has success, failure, regression, and diagnostic tests where applicable.
- Tests are fact records checked by a `Rules` schema.
- Source files stay below 500 lines. Split by responsibility before a file becomes shallow.
- Comments state the design, the invariant, or the phase boundary. They never narrate history and never carry issue numbers.
- Never hide a failing gate, update an expectation without inspecting the semantic change, or claim a numeric or safety guarantee without its evidence.
- Never spell out `Result[T, KitError]` or a state and value pair in a signature. Use `Fallible`, `Threaded`, and the state's own alias.

## Gates

Run before every commit that touches `src`, `test`, or `tools`:

```bash
pudu check $(find src test tools -name '*.pudu')
pudu fmt --check src test tools
pudu lint src test tools
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
```

## Completion

- Code and wiki match in the same change.
- Update the backlinks (`## Referenced by`), the affected Maps of Content, and `wiki/CHANGELOG.md`.
- If work remains, leave a handoff page under `wiki/handoffs/` with exactly one next action.
