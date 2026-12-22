---
type: module
path: "@root/src/Kit/Classical/Trees/Forest.pudu"
fidelity: Active
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, classical, trees, forest, bagging]
aliases: [Forest, Kit.Classical.Trees.Forest]
---

# Forest

> `@Kit.Classical.Trees.Forest`: bagged trees. Each tree sees a bootstrap sample, and the answers are averaged.

## Purpose

One tree overfits its sample. Averaging trees that see different samples lowers the variance of the answer. Each tree gets its own forked random stream, so the forest is reproducible from one seed.

## Interface

### Signatures

```pudu
export type ForestSettings = { trees: Int, tree: TreeSettings }
export type Forest = { trees: Array[Tree] }

export fn fitForest(stream: &Stream, table: &Table, goal: Goal, settings: &ForestSettings) -> Fallible[Forest]
export fn predictForest(forest: &Forest, features: &Tensor) -> Fallible[Array[Float64]]
```

### Governance

- `trees` must be at least one. Any other value is refused with `InvalidArgument`. The tree settings are checked by `checkTree` in [[src/Kit/Classical/Trees/Tree]].
- Tree `i` uses the stream `fork(stream, i)`. Forking does not advance the input stream, so the same seed gives the same forest.
- Each tree draws as many rows as the table has, with replacement, from its forked stream. It then grows a tree on those rows, continuing the same forked stream.
- The forest holds only its trees. Each tree keeps its own class list.
- For regression, the answer is the mean of the tree answers.
- For classification, the answer is the mean of the tree class fractions. The class with the largest mean wins. Ties take the lowest class.
- `predictForest` refuses a feature width that differs from the fitted width with `ShapeMismatch`.

### Linkage

- **Requires:** [[src/Kit/Classical/Trees/Tree]], [[src/Kit/Classical/Data/Table]] (`matrixOf`, `rowsOf`), [[src/Kit/Random/Sources/Stream]], [[src/Kit/Core/Errors/Error]].
- **Consumed by:** [[test/Kit/ClassicalTest]].

## Algorithm

1. For each tree index, fork the stream with that index as the lane.
2. Draw `rows` indices with `below(rows)` from the forked stream. These are the sampled rows.
3. Grow a tree on the sampled rows with the same forked stream.
4. Collect the trees. At prediction, each tree's leaf answers are averaged per row, then the goal's rule applies through `decided`.

## Negative Logic (Prohibited Paths)

- Do NOT share one stream across trees. A shared stream would make each tree depend on the order the trees were grown in.
- Do NOT average class labels. Averaging fractions keeps the vote weighted by each tree's confidence.

## Edge Cases

- One tree is a bootstrap-fit tree with the same answers as that tree on its sample.
- A table where every row is the same gives trees that all predict that value.

## Depth

DEPTH MODERATE. Two functions over a list of trees. Deletion test: the bootstrap, the fork rule, and the vote rule would be spread across callers.

## Grill Log

- **Q:** Why does each tree get a forked stream and not the next draw of one stream?
  **A:** A fork keeps each tree fixed by its index. Adding a tree later does not change the trees before it. _Rejected:_ one shared stream drawn in order. **RESOLVED**
- **Q:** Why do ties in the vote go to the lowest class?
  **A:** The same rule is used by the tree and the neighbours, so one tie rule covers the unit. _Rejected:_ a random tie break. **RESOLVED**

## Referenced by

- [[src/Kit/Classical/_MOC]]
- [[src/Kit/Classical/Trees/Tree]]
- [[test/Kit/ClassicalTest]]
