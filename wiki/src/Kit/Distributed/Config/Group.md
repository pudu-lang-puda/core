---
type: module
path: "@root/src/Kit/Distributed/Config/Group.pudu"
fidelity: Active
subsystem: "[[Distributed computing]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, distributed, config, process, group]
aliases: [GroupConfig, Kit.Distributed.Config.Group]
---

# Group (Config)

> `@Kit.Distributed.Config.Group`: the options of a process group, one record for the host and for each member.

## Purpose

Holds the settings that a process group needs before it starts. Every member of one group passes the same name and size. Each member passes its own wanted rank, or none. The record has no behaviour of its own. Its checks live in [[src/Kit/Distributed/Schemas/Group]].

## Interface

### Signatures

```pudu
export type GroupOptions = { name: Str, host: Str, port: Int, size: Int, rank: Option[Int], patience: Int }
```

### Governance

- `name` decides which processes join together. Only processes with the same name join the same group.
- `host` and `port` give the address where rank zero listens. A port of zero asks the host for any free port.
- `size` is the number of processes in the group, rank zero included.
- `rank` is the rank this process wants, or `None` for any free rank. The rank is only a wish: see [[src/Kit/Distributed/Process/Group]].
- `patience` is the time in milliseconds that a process waits for the others to join, and for each answer of the group.

### Linkage

- **Requires:** none. The record uses only the core `Option` and `Str` types.
- **Consumed by:** [[src/Kit/Distributed/Schemas/Group]] (the checks) and [[src/Kit/Distributed/Process/Group]] (the start and the join).
- **Consumed by tests:** [[test/Kit/ProcessGroupTest]].

## Algorithm

This module has no algorithm. The record is built by the caller and read by the schema and by the group.

## Negative Logic (Prohibited Paths)

- Do NOT read a value from the environment into this record. The caller states every field.
- Do NOT add a default for a field. A default would hide a missing setting.

## Edge Cases

- A `rank` of `None` means any free rank. A `rank` of `Some(0)` names rank zero, which only the host holds.
- A `port` of zero is valid for the host. A member must name the host's real port, so it cannot use zero.

## Depth

DEPTH DEEP. The record fixes the contract between the caller, the schema, and the group. Deletion test: without this record, each function would take six loose arguments, and a caller could pass a name for one group and a size for another.

## Grill Log

- **Q:** Why does one record hold both the host and the member settings?
  **A:** Every process of a group reads the same name, size, and patience. The host also reads its port. One record keeps the members and the host in step. _Rationale:_ a single contract means one schema checks every start. _Rejected:_ separate host and member records. **RESOLVED**
- **Q:** Why is the wanted rank optional?
  **A:** Some processes need a particular rank, such as a process that reads a shard by its rank. Others take whichever rank is free. _Rationale:_ the group gives a wanted rank first and fills the rest in arrival order. _Rejected:_ a required rank for every member. **RESOLVED**
- **Q:** Why is the patience in milliseconds?
  **A:** Callers set the wait in human units, and the group converts it to monotonic nanoseconds once. _Rationale:_ one unit in the record keeps the schema simple. **RESOLVED**

## Referenced by

- [[src/Kit/Distributed/Schemas/Group]]
- [[src/Kit/Distributed/Process/Group]]
- [[test/Kit/ProcessGroupTest]]
