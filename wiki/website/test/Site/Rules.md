---
type: test
path: "website/test/Site/Rules.pudu"
fidelity: Active
tags: [test, website, support]
aliases: [Rules, Test rules]
---

# Rules

## Purpose

The test helper the four site suites share. It builds a validator from coded rules over a record of facts, reports the rules a record breaks, and runs a suite.

Used by [[website/test/Site/CatalogTest]], [[website/test/Site/ViewTest]], [[website/test/Site/PublishTest]], and [[website/test/Site/BlogTest]].

## Exports

- `schema[T](rules: Array[Rule.Rule[T]]) -> Validator.Validator[T]`: a validator that runs every rule in order.
- `check[T, V](name, select, predicate, code, message) -> Rule.Rule[T]`: one coded rule. `select` reads the fact and `predicate` accepts it.
- `holds[T](validator: &Validator.Validator[T], facts: T) -> Bool`: whether the facts satisfy every rule. Each broken rule is written to the error stream with its code and message.
- `report(checks: &Test.Suite) -> Int`: runs a suite, writes each failure to the error stream, and gives the exit code.

## Invariants

- A failing test names the rule that broke, by its code.

## Grill Log

- **Q:** Why name the broken rule in the log?
  **A:** A failing test should say which expectation broke. _Rationale:_ the code is stable across edits. _Rejected:_ a plain `false`. **Status:** RESOLVED

- **Q:** Why is the helper shared and not written in each suite?
  **A:** Every suite checks its facts the same way. _Rationale:_ the repository's validation pattern is one schema builder. _Rejected:_ a separate check in each suite. **Status:** RESOLVED

## Referenced by

- [[website/_MOC]]
- [[website/test/Site/BlogTest]]
- [[website/test/Site/CatalogTest]]
- [[website/test/Site/PublishTest]]
- [[website/test/Site/ViewTest]]
