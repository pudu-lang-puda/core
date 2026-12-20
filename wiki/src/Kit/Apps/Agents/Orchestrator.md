---
type: module
path: "@root/src/Kit/Apps/Agents/Orchestrator.pudu"
fidelity: Active
subsystem: "[[Apps]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, apps, agents, memory, workflow, multi-agent, hitl]
---

# Orchestrator (Apps)

> `@Kit.Apps.Agents.Orchestrator`: Native agent coding primitives — short-term + long-term semantic `AgentMemory`, durable stateful `WorkflowState` with human-in-the-loop approval gates, and `MultiAgentHub` message routing.

## Grill Log
- **Q:** How does the agent orchestrator keep durable execution and human-in-the-loop workflows pure and serializable?
  **A:** `WorkflowState` and `AgentMessage` are immutable value records (`derives Show, Ord, Encode, Decode`) with explicit `Pending` / `AwaitingApproval` / `Completed` / `Failed` status transitions, so any workflow can pause for approval, serialize to JSON, and resume cleanly without hidden mutable state. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[examples/Project3ProductionAgent]]
