---
type: module
path: "@root/src/Kit/Distributed/Schemas/Group.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, schemas, validation, process, group]
aliases: [GroupSchemas, Kit.Distributed.Schemas.Group]
---

# Group (Schemas)

> `@Kit.Distributed.Schemas.Group`: dedicated validation schema for `GroupOptions`.

## Purpose

Keeps the checks of `GroupOptions` in the `Schemas` tier, so that [[src/Kit/Distributed/Process/Group]] refuses a bad start before it binds a port or opens a socket. The checks are built with `schema` and `check` from [[src/Kit/Core/Validation/Rules]].

## Interface

### Signatures

```pudu
export fn groupOptionsSchema() -> Validator.Validator[GroupOptions]
export fn validateGroupOptions(options: &GroupOptions) -> Validation.ValidationResult
export fn enforceGroupOptions(options: GroupOptions) -> Fallible[GroupOptions]
```

### Governance

- `DIST0201`: `name` has from 1 to 256 characters.
- `DIST0202`: `host` is not empty.
- `DIST0203`: `port` is from 0 to 65535. Zero asks for a free port.
- `DIST0204`: `size` is from 1 to 1024.
- `DIST0205`: when `rank` is `Some`, the rank is inside the size, so it is from 0 to `size - 1`.
- `DIST0206`: `patience` is at least 1 millisecond.
- `enforceGroupOptions` returns the options unchanged when every rule passes. It refuses a failing value with `InvalidArgument`, and it never supplies a default.

### Linkage

- **Requires:** [[src/Kit/Distributed/Config/Group]] (`GroupOptions`), [[src/Kit/Core/Validation/Rules]] (`schema`, `check`), [[src/Kit/Core/Errors/Error]] (`InvalidArgument`).
- **Consumed by:** [[src/Kit/Distributed/Process/Group]] (`open`, `join`), and the test [[test/Kit/ProcessGroupTest]].

## Algorithm

1. `groupOptionsSchema` builds one `schema` over `GroupOptions` with six `check` rules, one per code.
2. `validateGroupOptions` runs the schema and returns every failing rule. It does not stop at the first failure.
3. `enforceGroupOptions` runs `validateGroupOptions`. On any failure it returns an error that names the first code. On success it returns the options.

## Negative Logic (Prohibited Paths)

- Do NOT clamp a value to the nearest bound. A size of 2000 is refused, not cut to 1024.
- Do NOT accept a rank outside the size. Such a rank could never be given.
- Do NOT check the rank when it is `None`. A missing wish is valid.

## Edge Cases

- A name of 256 characters passes, and a name of 257 characters fails `DIST0201`.
- A port of 65535 passes, and 65536 fails `DIST0203`.
- A rank of `size - 1` passes, and a rank of `size` fails `DIST0205`.
- A patience of 1 passes, and 0 fails `DIST0206`.

## Depth

DEPTH DEEP. Every bound of a group start lives here. Deletion test: without this schema, a group would start with an empty host or a rank nobody can take, and the error would appear only after a socket is open and a member waits.

## Grill Log

- **Q:** Why refuse a bad start before the socket opens?
  **A:** A host that binds a port and then refuses its own options leaves members that connect and wait. _Rationale:_ the checks run first, so a bad start costs nothing. _Rejected:_ checks spread through the group code. **RESOLVED**
- **Q:** Why is the port range from 0 to 65535?
  **A:** Zero asks the operating system for a free port, and the rest are the valid port numbers. _Rationale:_ the host reads back the real port after it binds. **RESOLVED**
- **Q:** Why are all six rules reported together?
  **A:** A caller that fixes one setting should see the other faults at once. _Rationale:_ the validation result lists every failing rule. _Rejected:_ stopping at the first fault. **RESOLVED**

## Referenced by

- [[src/Kit/Distributed/Process/Group]]
- [[test/Kit/ProcessGroupTest]]
