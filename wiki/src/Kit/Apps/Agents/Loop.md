---
type: module
path: "@root/src/Kit/Apps/Agents/Loop.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, apps, agents, tools]
---

# Loop (Agents)

> `@Kit.Apps.Agents.Loop`: native tool registry, structured tool call dispatch, and deterministic multi-step agent state machine.

## Grill Log
- **Q:** What happens when an agent calls an unregistered tool?
  **A:** Returns `Error.UnsupportedOperation` naming the tool instead of crashing. _Rationale:_ callers can recover or retry. _Rejected:_ silent empty output. **RESOLVED**

## Referenced by
[[test/Kit/InteropAppsTest]]
