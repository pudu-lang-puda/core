# Contributing to pudu-lang-puda/core

The wiki vault under `wiki/` is the source of truth. Read `wiki/00-INDEX.md` and `wiki/grammar/pudu.md` before changing code, and create or update a module's mirrored page under `wiki/src/` before editing its code.

## Branches

- `dev` is the integration branch. Work lands here.
- `main` is release-only. It moves only when a release is cut, and never receives feature work directly.
- Work happens on `feature/<issue>-<slug>`, branched from `dev`. Fixes use `fix/<issue>-<slug>`, and wiki-only changes use `docs/<issue>-<slug>`.

## Commits

Commit messages follow `type(scope): imperative summary refs #<issue>`, for example:

```
feat(tensor): add strided view for transposed layouts refs #12
```

Every commit names its issue. A commit that touches several units is split by unit.

## Pull requests

- Open pull requests against `dev`.
- A pull request states the wiki pages it changes and carries the output of the gate commands below.
- Semantic or public changes need the Architect's review. Every pull request needs the Forensic Guardian's wiki-parity review.

## Code

- Folders are dependency layers and tiers declared in `units.toml`. A module imports only what its unit and layer allow.
- Every closed kind dispatches through a `const` factory table keyed by the enum.
- Every file and exported type starts with `/** @Kit.<Unit>.<Folder>.<Entity> — intent */`, and every function and constant carries a `///` comment.
- Every export carries `@since("0.1.0")`.
- Keep every source file below 500 lines.
- Never spell out `Result[T, KitError]` or a state and value pair in a signature. Use `Fallible`, `Threaded`, and the state's own alias.

## Gates

Run every gate locally before opening a pull request. The continuous integration workflow runs the same sequence.

```bash
pudu check $(find src test tools -name '*.pudu')
pudu fmt --check src test tools
pudu lint src test tools
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
```

Run the gates at the optimisation level the release uses. A failing gate is fixed, never skipped.

## Tests

Every feature needs success, failure, regression, and diagnostic tests where applicable. Tests are written as fact records checked by a `Rules` schema; see `wiki/architecture/QUALITY.md`.
