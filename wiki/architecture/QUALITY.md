---
type: architecture
tags: [architecture, quality, gate]
aliases: [Quality, Validation Discipline]
---

# Quality

Quality is enforced in four places: the validators at unit boundaries, the fact-record tests, a mutation sanity pass, and the CI sequence. A feature is not complete until all four hold.

## Validation through internal fluent rules

Every unit that accepts external data exports a validator and an enforcement function.

- A validator is built with `Rules.schema([...])` from rules made by `Rules.check(name, select, predicate, code, message)`. Rules come from the `PuduLangValidator` package through the internal wrapper in [[src/Ai/Core/Validation/Rules]].
- Each unit exports `validateX`, which returns the validation result for inspection, and `checked`, or an `enforce` call, which converts a failing result into `AiError` at the boundary.
- Predicates shared by several units live in [[src/Ai/Core/Validation/Predicates]] and are composed, never copied.
- A rule failure carries a stable code in the `AI` range, for example `AI0301` for workers out of range.

The rule for the boundary is that callers outside the unit never see an unchecked value. The seam is described in [[seams/Validation]] and the decision in [[decisions/ADR-0004-internal-fluent-validation]].

## Fact-record tests

Tests are not a list of assertions scattered through functions. Each test builds a fact record: a Pudu record whose fields hold the observed values of one scenario, such as `RoundingFacts` in the core suite. A `Rules` schema then checks the record. A failing rule names the fact, the code, and the message.

Consequences:

- The expected values are written once, in the rule, next to the name of the fact they describe.
- A failing scenario names the fact that broke, which makes the output diagnostic.
- Float expectations use the exact binary64 literal the reference produces, and are checked at the optimisation level the release uses.

## Coverage each feature needs

| Kind | Required |
| --- | --- |
| Success | A test for the documented happy path. |
| Failure | A test that the documented refusal or error code occurs. |
| Regression | A test named for the defect it prevents. |
| Diagnostic | Where a feature renders output, a test that the rendered text is stable. |

## Mutation sanity

After a change, a deliberate mutation of one rule or one table entry must make a fact rule fail. The mutation is reverted before commit. A test suite that still passes under mutation is not evidence and the change is reopened.

## Gates in CI

The continuous integration workflow in `.github/workflows/ci.yml` runs on pushes and pull requests to `main` and `dev`. It installs the pinned compiler from its published archive, verifies the archive checksum, and then runs, in order:

| Step | Command |
| --- | --- |
| Version | `pudu version` |
| Install | `pudu install --locked` |
| Check | `pudu check $(find src test tools -name '*.pudu')` |
| Format | `pudu fmt --check src test tools` |
| Lint | `pudu lint src test tools` |
| Unit dependency graph | `pudu run tools/Dag.pudu check` |
| Unit dependency graph suite | `pudu test tools/DagTest.pudu` |
| Test | `pudu test test` |

A failing step is never hidden, skipped, or marked as expected. The local run reproduces the same sequence before a pull request is opened, see [CONTRIBUTING](../../CONTRIBUTING.md).

## Evidence before claims

- A claim that the package is correct for a numeric property requires a fact test that checks that property.
- A claim of formal or safety guarantees requires the evidence named in the decision that makes it. Without that evidence the claim is not made.

## Referenced by

- [[00-INDEX]]
- [[architecture/_MOC]]
- [[architecture/LAYERS]]
- [[grammar/pudu]]
- [[seams/Validation]]
- [[decisions/ADR-0004-internal-fluent-validation]]
- [[subsystems/Qualification]]
