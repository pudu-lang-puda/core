---
type: moc
tags: [moc, adr]
aliases: [Decisions, ADRs]
---

# Decisions

Architecture decision records. Each records a decision that is settled; a record is revised by a new record, not by rewriting history.

| ADR | Status | Decision |
| --- | --- | --- |
| [[decisions/ADR-0001-single-package-internal-units]] | accepted | One package, one root `Kit`, units declared in `units.toml` and enforced by the gate. |
| [[decisions/ADR-0002-binary64-lane-storage]] | accepted | Tensors are stored as packed binary64 lanes; narrower dtypes are rounded on write. |
| [[decisions/ADR-0003-folder-tiers]] | accepted | Folders are dependency tiers inside a unit, gated by DAG012 and DAG013. |
| [[decisions/ADR-0004-internal-fluent-validation]] | accepted | Validators are built with schema and check, exported as validateX, and enforced to KitError. |
| [[decisions/ADR-0005-refuse-before-guess]] | accepted | The runtime refuses an operation no backend declares; it never guesses a substitute. |
| [[decisions/ADR-0006-hasvalidator-provider]] | accepted | Trait-keyed validation provider: validated records implement HasValidator, generic validate/validateOk and explicit run execute schemas, Rules delegates to Provider, and Validator.validate lives only in Provider; deriving HasValidator is rejected. |
| [[decisions/ADR-0007-website-edge-rendering]] | accepted | The website is its own Pudu project. Articles and the API reference come from the pinned docgen; the explorer and not-found page are rendered per request by a Pudu program compiled to C11, run as WebAssembly in a Worker on the free plan. |

## Referenced by

- [[00-INDEX]]
- [[architecture/_MOC]]
