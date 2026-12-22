---
title: "Contributing"
description: "Branches, commit format, required checks, and review expectations for changes to the core package."
---

# Contributing

This page restates the contribution rules found in the repository's `CONTRIBUTING.md`. Where this page and that file disagree, the file governs.

## Branches

- `dev` is the integration branch, and all work is merged into it.
- `main` is reserved for releases. It advances only when a release is cut and receives no feature work directly.
- Feature work is placed on `feature/<issue>-<slug>`, branched from `dev`. Fixes use `fix/<issue>-<slug>`, and changes limited to the wiki use `docs/<issue>-<slug>`.

## Commits

Each commit message takes the form `type(scope): imperative summary refs #<issue>`, and each commit cites its issue. A commit that spans several units is divided so that each unit has its own commit. For example:

```text
feat(tensor): add strided view for transposed layouts refs #12
```

## Pull requests

- Target pull requests at `dev`.
- List the wiki pages that the change affects, and attach the output of the gate commands listed below.
- A semantic or public change requires review by the Architect role. Each pull request requires a wiki parity review.
- Repair any failing gate. Gates must not be skipped.

## Code

- Units and the ordering of their folders are declared in `units.toml`. A module may import only what its unit declares.
- Each closed kind is dispatched through a `const` factory table keyed by the enum.
- Every file and exported type begins with a header comment that names its unit, folder, and entity, followed by a brief statement of intent. Every function and constant has a `///` comment.
- Each export is annotated with `@since("0.1.0")`.
- Each source file must stay under 500 lines.

## Checks

Run every gate locally before opening a pull request. Continuous integration executes the same sequence:

```bash
pudu check $(find src test tools -name '*.pudu')
pudu fmt --check src test tools
pudu lint src test tools
pudu run tools/Dag.pudu check
pudu test tools/DagTest.pudu
pudu test test
```

The verification list in the README also names `examples` among the same commands.

## Tests

Each feature requires success, failure, regression, and diagnostic tests, where these apply. Tests are authored as fact records that a `Rules` schema verifies. The existing suites can be found at [test/Kit](https://github.com/pudu-lang-puda/core/tree/main/test/Kit).
