---
type: module
path: "@root/src/Kit/Core/Platform/Device.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: SHALLOW
tags: [module, platform, core, device]
aliases: [Device, device-kinds]
---

# Device

> `@Kit.Core.Platform.Device`: where tensor storage lives and which accelerator families exist.

## Purpose

Names the closed set of execution device families, pairs a family with an ordinal, and records whether each family shares memory with the host. The unified-memory flag decides whether a transfer is a no-copy hand-off.

## Interface

### Signatures

```pudu
export type DeviceKind = Cpu | Metal | Cuda | OpenCl | Vulkan

export type Device = { kind: DeviceKind, ordinal: Int }

export type KindInfo = { name: Str, unified: Bool }

export const CPU: Device = Device{kind: Cpu, ordinal: 0}

export fn info(kind: DeviceKind) -> KindInfo
export fn render(device: &Device) -> Str
```

### Governance

- The family table holds one `KindInfo` per `DeviceKind`. The fallback record is unreachable while the table is complete.
- `CPU` is the only constant device. Accelerator ordinals are enumerated at run time by backends, not declared here.
- `unified` is a property of the family, not of an individual device.

### Linkage

- **Requires:** none.
- **Consumed by:** none inside the audited set. The [[Error]] kind `DeviceUnavailable` is raised by backends, not by this module.

## Algorithm

1. `info(kind)` looks up `KINDS`. A miss returns the `unknown` record, which is not unified.
2. `render(device)` joins the family name, a colon, and the ordinal, for example `metal:1`.
3. Callers read `unified` to decide whether a transfer between host and device copies bytes.

## Negative Logic (Prohibited Paths)

- Do NOT treat a device ordinal as validated. This module does not check that the ordinal exists.
- Do NOT branch on family names in callers. Read `unified` or add a family to the table.
- Do NOT declare constant devices for accelerator ordinals.

## Edge Cases

- `render` of an ordinal that does not exist is well-formed text. Existence is a backend question.
- A family missing from the table reads as non-unified, which selects the copying path. The safe default is the copy.

## Depth

DEPTH SHALLOW. Three facts and a text rendering. The value is the single place where the memory model of a family is recorded.

## Grill Log

- **Q:** Should the memory model live in the family table?
  **A:** Yes. Transfer policy is a function of the family, so it is recorded with the family name. _Rationale:_ callers ask one question, whether the family is unified, and need no backend branches. _Rejected:_ per-backend conditionals in every transfer path. **RESOLVED**
- **Q:** Should accelerator devices be declared as constants?
  **A:** No. Only the CPU is a constant, since it always exists. _Rationale:_ accelerator counts vary per host and are discovered at run time. _Rejected:_ constants per ordinal, which would encode a host layout. **RESOLVED**
- **Q:** Should a missing family default to unified?
  **A:** No. The default is non-unified, so the copying path is taken. _Rationale:_ copying is always correct; a false no-copy hand-off is not. _Rejected:_ defaulting to unified for speed. **RESOLVED**

## Variants

- Rejected: a device record carrying the memory flag per instance. The flag would be duplicated across every ordinal and could disagree within one family.

## Referenced by

None inside the audited set.
