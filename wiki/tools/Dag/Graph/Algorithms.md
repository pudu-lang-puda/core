---
type: module
path: "@root/tools/Dag/Graph/Algorithms.pudu"
fidelity: Active
subsystem: "[[Dependency gate]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tool, dependency-gate, graph]
aliases: [Dag.Graph.Algorithms, graph kernels]
---

# Dag.Graph.Algorithms

> /** @Tools.Dag.Graph.Algorithms — graph algorithms over integer-indexed adjacency lists */

## Purpose

The generic graph kernels of the gate: strongly connected components, a dependencies-first order with its blocked remainder, adjacency reversal, reachability in one walk, and a cycle path through a member set. Nodes are integers; a node's list holds the nodes it depends on. The module knows nothing about units, layers, or findings, so it can be tested over fixed adjacency lists.

## Interface

### Signatures

```pudu
export type Ordering = { order: Array[Int], blocked: Array[Int] }

export fn tarjan(adjacency: &Array[Array[Int]]) -> Array[Array[Int]]
export fn kahn(adjacency: &Array[Array[Int]]) -> Ordering
export fn reverse(adjacency: &Array[Array[Int]]) -> Array[Array[Int]]
export fn reachable(adjacency: &Array[Array[Int]], starts: &Array[Int]) -> Array[Bool]
export fn cyclePath(adjacency: &Array[Array[Int]], members: &Array[Int], start: Int) -> Array[Int]
```

The private `TarjanState` record threads the index, low-link, stack, and component list through one walk. The private helpers `connect`, `walk`, `filledInts`, `filledBools`, `distinct`, and `smallest` carry no contract beyond the exports.

### Governance

- Components are returned dependencies first: a component appears only after every component it depends on.
- `kahn` places a node only when all its distinct dependencies are placed. Nodes in a cycle, and nodes that depend on one, are reported as `blocked`, never ordered.
- `reverse` keeps duplicate edges as duplicate entries in the output lists; `kahn` removes duplicates itself before counting, so duplicates never block a node.
- Ties in `kahn` go to the lowest index, so the build order is deterministic for a fixed manifest.

### Linkage

- **Requires:** none inside the gate; standard collection and set types only.
- **Consumed by:** [[tools/Dag/Checks/Analysis]] (`@root/wiki/tools/Dag/Checks/Analysis.md`) for cycles, build order, impact, and requirements; [[tools/DagTest]] (`@root/wiki/tools/DagTest.md`) for fixed-graph facts.

## Algorithm

Tarjan (components):

1. For each node not yet indexed, run a depth-first visit that assigns an index and a low-link, and pushes the node on a stack.
2. For each edge to an indexed node that is still on the stack, lower the current low-link to that node's index. For each edge to an unindexed node, visit it first and then lower the low-link to its low-link.
3. When a node's low-link equals its index, pop the stack down to that node; the popped nodes form one component. The component is reversed so its members come out in discovery order.

Kahn (order):

1. Count the distinct dependencies of every node; nodes with none are ready.
2. Repeatedly take the lowest-index ready node, append it to the order, and decrement the waiting count of each distinct dependent; a dependent that reaches zero becomes ready.
3. Nodes still waiting at the end are the blocked set.

Reachability:

1. Start from the given nodes on a frontier stack; pop, mark, and push unmarked targets. The result marks every node reached, the starts included.

Cycle path:

1. Restrict the walk to the member set and search depth first from the start, avoiding revisits, for an edge back to the start. Return the path that closes the loop, or empty when none exists.

## Negative Logic (Prohibited Paths)

- Do not key any function on unit names; the kernels take integer indices only.
- Do not return an order that includes a node inside a cycle.
- Do not add a traversal that mutates the caller's adjacency; all inputs are borrowed read-only.
- Do not add a graph fact here that needs layer or category knowledge; that belongs in [[tools/Dag/Checks/Analysis]].

## Edge Cases

- An empty adjacency: components, order, and reachable marks are all empty.
- A self-loop `[0]` is a single-node component; the gate reports it as a self-loop finding in the analysis, not as a cycle here.
- An edge to an out-of-range index is not guarded and would fail at indexing; the analysis filters unknown targets before calling these kernels.
- The Tarjan walk is recursive. Very deep dependency chains consume one call frame per node on the way down; the manifest size makes this a theoretical rather than an observed limit.
- `cyclePath` returns the first closing path it finds, not a shortest one.

## Depth

Deep. Five exports hide the whole component, order, and reachability machinery behind integer adjacency, which is the one representation every caller can build cheaply. Deletion test: removing the module scatters the same loops and bookkeeping through the analysis and tests.

## Grill Log

- **Q:** Why Tarjan for cycles instead of checking each unit for a path back to itself?
  **A:** Tarjan returns every strongly connected component in one pass, so each loop is reported once with all its members. _Rationale:_ one finding per loop keeps the diagnostic readable when several units share a loop. _Rejected:_ per-unit reachability (reports the same loop once per member and cannot group it).
- **Q:** Why build order from Kahn over structural edges only?
  **A:** Dev and test edges may legitimately point against the production order, and a build order must respect only what must be built first. _Rationale:_ this keeps `order` consistent with the production build. _Rejected:_ ordering over every edge (a test dependency would block production order).
- **Q:** Why keep blocked units out of the order rather than appending them?
  **A:** A blocked unit has no valid position; placing it anywhere would invite a build that cannot succeed. _Rationale:_ the analysis reports the loop as a fatal finding, so the order is informational for healthy graphs only. _Rejected:_ appending blocked units in index order (looks like a valid order and is not).
- **Q:** Should `cyclePath` return the shortest loop?
  **A:** No. Any closing path inside the component is a valid explanation of the loop. _Rationale:_ a shortest-path search adds cost for a diagnostic that only needs one readable witness. _Rejected:_ breadth-first shortest cycle (more code for the same information).

## Variants

- Iterative Tarjan with an explicit stack: deferred. The recursion depth equals the longest dependency chain, which is bounded by the unit count, and the present manifest is far below any practical limit.
- Set-based adjacency: rejected; integer lists are cheaper to build and the callers already index by position.

## Referenced by

[[tools/Dag/Checks/Analysis]] · [[tools/DagTest]]
