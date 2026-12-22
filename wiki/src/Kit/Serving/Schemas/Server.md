---
type: module
path: "@root/src/Kit/Serving/Schemas/Server.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, schemas, validation, server]
aliases: [ServerSchemas, Kit.Serving.Schemas.Server]
---

# Server (Schemas)

> `@Kit.Serving.Schemas.Server`: dedicated validation schema for `ServerOptions`.

## Purpose

Keeps the checks of `ServerOptions` in the `Schemas` tier, so that [[src/Kit/Serving/Http/Server]] refuses a bad start before it binds a port. The checks are built with `schema` and `check` from [[src/Kit/Core/Validation/Rules]]. The most important check is that `admitted` is less than `workers`. Then health always has a free worker, even when every admitted generation is running.

## Interface

### Signatures

```pudu
export fn serverOptionsSchema() -> Validator.Validator[ServerOptions]
export fn validateServerOptions(options: &ServerOptions) -> Validation.ValidationResult
export fn enforceServerOptions(options: ServerOptions) -> Fallible[ServerOptions]
```

### Governance

- `host` has at least one character. Rule `SRV0101`.
- `port` is from 0 to 65535. Zero asks for a free port. Rule `SRV0102`.
- `workers` is from 2 to 256. Rule `SRV0103`.
- `admitted` is at least 1 and less than `workers`. Rule `SRV0104`.
- `bodyLimit` is at least 1. Rule `SRV0105`.
- `patience` is at least 1 millisecond. Rule `SRV0106`.
- `tokens` is at least 1. Rule `SRV0107`.
- `validateServerOptions` runs every rule and returns every failing rule. It does not stop at the first failure.
- `enforceServerOptions` returns the options unchanged when every rule passes. Otherwise it returns an `InvalidArgument` error whose message joins every failing rule with `; `. It never supplies a default.

### Linkage

- **Requires:** [[src/Kit/Serving/Config/Server]] (`ServerOptions`), [[src/Kit/Core/Validation/Rules]] (`schema`, `check`, `enforce`), [[src/Kit/Core/Validation/Provider]] (`run`), [[src/Kit/Core/Errors/Error]] (`InvalidArgument`), and the external `PuduLangValidator` result types.
- **Consumed by:** [[src/Kit/Serving/Http/Server]] (`open`), and the test [[test/Kit/ServingTest]].

## Algorithm

1. `serverOptionsSchema` builds one `schema` over `ServerOptions` with one `check` for each rule in Governance.
2. `validateServerOptions` runs the schema on a copy of the options and returns the result.
3. `enforceServerOptions` runs `Rules.enforce`. It returns the options when no rule fails, and the `InvalidArgument` error otherwise.

## Negative Logic (Prohibited Paths)

- Do NOT clamp `admitted` to `workers - 1`. A value that does not fit is refused.
- Do NOT accept `admitted` equal to `workers`. Health would then wait behind the generations.
- Do NOT clamp any value to the nearest bound. A `workers` of 0 is refused, not raised to 2.

## Edge Cases

- `workers` of 8 with `admitted` of 7 passes. `admitted` of 8 fails.
- `workers` of 1 fails, because no `admitted` value from 1 up is below it.
- A `port` of 65535 passes, and 65536 fails.
- A `patience` of 1 passes, and 0 fails.

## Depth

DEPTH DEEP. Every bound of a server start lives here. Deletion test: without this schema, a server could start with `admitted` equal to `workers`. Health would then queue behind the generations, and the fault would appear only under load.

## Grill Log

- **Q:** Why refuse `admitted` equal to `workers` rather than accept it?
  **A:** With equal counts every worker can hold a generation, and health has no worker left. _Rationale:_ health must answer during a generation. _Rejected:_ a warning. **RESOLVED**
- **Q:** Why refuse a bad start before the port is bound?
  **A:** A server that binds and then refuses its own options leaves a port that clients can reach. _Rationale:_ `open` runs the checks before it listens, so a bad start costs nothing. **RESOLVED**
- **Q:** Why are all rules reported together?
  **A:** A caller that fixes one setting should see the other faults at once. _Rationale:_ the validation result lists every failing rule, and the error message joins them. _Rejected:_ stopping at the first fault. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
