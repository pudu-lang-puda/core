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
- **Q:** Why does `stepWorkflow` return a workflow that is already `Completed` or `Failed` unchanged?
  **A:** A caller that steps until the workflow stops must still see that it failed. Rewriting a `Failed` workflow to `Completed` would read as success and hide the error, so stepping a finished workflow is a no-op and the status and trace the executor produced stay as they are. **RESOLVED**

## Referenced by
[[test/Kit/PlatformTest]] · [[test/Kit/FailureStateTest]] · [[examples/Project3ProductionAgent]]
