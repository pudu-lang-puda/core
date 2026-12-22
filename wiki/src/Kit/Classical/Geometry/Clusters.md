---
type: module
path: "@root/src/Kit/Classical/Geometry/Clusters.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, classical, geometry, clusters, k-means]
aliases: [Clusters, Kit.Classical.Geometry.Clusters]
---

# Clusters

> `@Kit.Classical.Geometry.Clusters`: k-means with spread-out random starts, and the best of several restarts.

## Purpose

Groups rows into a fixed number of clusters. The starts are spread out, so the search does not begin with two centres in one place. Several restarts guard against a poor local answer.

## Interface

### Signatures

```pudu
export type ClusterSettings = { count: Int, steps: Int, restarts: Int }
export type Clusters = { centres: Array[Array[Float64]], labels: Array[Int], inertia: Float64 }

export fn fitClusters(stream: &Stream, features: &Tensor, settings: &ClusterSettings) -> Fallible[Clusters]
export fn nearestCentres(clusters: &Clusters, features: &Tensor) -> Fallible[Array[Int]]
```

### Governance

- `steps` and `restarts` must each be at least one. `count` must lie from one to the row count. Each refusal is `InvalidArgument` and names the setting.
- The features must be a rank-two tensor with at least one row and one column. Any other shape is refused with `ShapeMismatch`. Values that are not finite are refused with `InvalidArgument`.
- Restart `i` uses the stream `fork(stream, i)`. Forking does not advance the input stream.
- Each start chooses its first centre uniformly at random. Each next centre is a row drawn with probability proportional to its squared distance to the nearest centre chosen so far.
- If every such distance is zero, the drawn centre is row zero. Duplicate rows may therefore give equal centres.
- Each step assigns every row to its nearest centre. A tie goes to the lower centre index. Then each centre moves to the mean of its rows.
- An empty cluster takes the row farthest from its own centre. Each such row serves once, so two empty clusters never take the same row.
- A run stops when the labels stop changing, or after `steps` steps. The labels and inertia are then measured against the final centres.
- `inertia` is the sum of squared distances from each row to its nearest centre.
- The restart with the lowest inertia wins. A tie goes to the earlier restart.
- `fitClusters` answers the clusters. It does not return the stream.
- `nearestCentres` answers the nearest centre of each row. A width that differs from the centre width is refused with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Data/Table]] (`matrixOf`, `rowsOf`), [[src/Kit/Classical/Geometry/Neighbours]] (`squaredDistance`), [[src/Kit/Random/Sources/Stream]], [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. For each restart, draw the starts from its forked stream, one centre at a time, by squared distance.
2. Repeat up to `steps` times: assign rows to centres, move centres to their means, and stop if no label changed. An empty cluster takes the farthest row.
3. Compute the inertia of the final centres.
4. Keep the run with the lowest inertia.

## Negative Logic (Prohibited Paths)

- Do NOT leave an empty cluster empty. It would hold no rows and the centre would have no meaning.
- Do NOT take the first restart without comparing inertia. Restarts exist to be compared.

## Edge Cases

- `count` equal to the row count starts from distinct rows when the rows are distinct.
- Identical rows give zero distances. Every start then falls back to row zero.

## Depth

DEPTH DEEP. Start, assign, update, and restart form one loop with three rules: spread starts, empty-cluster repair, and lowest-inertia choice. Deletion test: each caller would need its own starts and its own repair, and results would differ by caller.

## Grill Log

- **Q:** Why are the starts drawn by squared distance?
  **A:** Centres far from the chosen ones are more likely. That spreads the starts and avoids the poor answers of uniform starts. _Rejected:_ uniform starts. **RESOLVED**
- **Q:** Why does the farthest row fill an empty cluster?
  **A:** That row is the one the current centres explain worst, so it gives the largest gain. _Rejected:_ removing the cluster, which would change the requested count. **RESOLVED**
- **Q:** Why are several restarts kept and compared by inertia?
  **A:** One run can end in a poor local answer. The inertia is the same measure for every run, so the comparison is fair. _Rejected:_ a single run. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[test/Kit/ClassicalTest]]
