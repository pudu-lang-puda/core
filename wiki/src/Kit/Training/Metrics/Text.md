---
type: module
path: "@root/src/Kit/Training/Metrics/Text.pudu"
fidelity: Active
subsystem: "[[Training]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, training, metrics, text, bleu, rouge, edit-distance]
aliases: [Text, Kit.Training.Metrics.Text]
---

# Text

> `@Kit.Training.Metrics.Text`: overlap and edit distance between produced and expected token sequences.

## Purpose

Scores generated text against reference text, over tokens that the caller chooses. It provides corpus BLEU from clipped n-gram counts, ROUGE-N and longest-common-subsequence recovery, and word error rate from edit distance. Scores over a corpus divide summed counts, and they never average per-sentence scores.

## Interface

### Signatures

```pudu
export type Overlaps = { matched: Array[Int], total: Array[Int], produced: Int, expected: Int }
export type Recovery = { precision: Float64, recall: Float64, f1: Float64 }

export fn overlaps(order: Int) -> Fallible[Overlaps]
export fn compare(seen: &Overlaps, produced: &Array[Str], references: &Array[Array[Str]]) -> Fallible[Overlaps]
export fn bleu(seen: &Overlaps) -> Float64
export fn rouge(produced: &Array[Str], reference: &Array[Str], order: Int) -> Fallible[Recovery]
export fn rougeLongest(produced: &Array[Str], reference: &Array[Str]) -> Fallible[Recovery]
export fn editDistance(produced: &Array[Str], reference: &Array[Str]) -> Int
export fn wordErrorRate(produced: &Array[Array[Str]], references: &Array[Array[Str]]) -> Fallible[Float64]
```

`Overlaps` and `Recovery` derive `Show`, `Ord`, `Encode`, and `Decode`.

### Governance

- `overlaps` needs an order of at least one. A smaller order is refused with `InvalidArgument`. It answers counts for orders one to `order`, all zero, with no sentence seen.
- `compare` adds one sentence and its references to the counts. A sentence with no reference is refused with `InvalidArgument`. For each order, an n-gram of the produced sentence matches as often as the reference that holds it most often, capped at its own count. The total for each order is the produced n-gram count. `expected` adds the length of the reference closest in length to the produced sentence, and the shorter of two equally close references wins.
- `bleu` is the geometric mean of the n-gram precisions, times a brevity penalty. It answers zero as soon as one order has no match, because no smoothing is applied. The penalty term is zero when the produced length is at least the expected length, and `1 - expected / produced` otherwise, so the score is multiplied by `exp` of that term.
- `rouge` is the n-gram recovery of one produced sequence against one reference. Precision divides the shared count by the produced n-gram count, recall by the reference n-gram count, and F1 is twice the shared count over the sum of both counts. A zero order is refused with `InvalidArgument`.
- `rougeLongest` is the same recovery, with the longest common subsequence as the shared count. Two empty sequences are refused with `InvalidArgument`.
- `editDistance` is the fewest insertions, deletions, and replacements that turn the produced tokens into the reference tokens.
- `wordErrorRate` is the total edit distance over the total reference token count, over all sentences. A count of produced sentences that differs from the reference count is refused with `ShapeMismatch`. A reference with no tokens is refused with `InvalidArgument`. The rate can exceed one.

### Linkage

- **Requires:** [[Float]], [[Option]], [[Error]], [[Json]], [[Order]], [[Show]].
- **Consumed by:** the test [[test/Kit/MetricReferenceTest]].

## Algorithm

1. `compare` counts the n-grams of each order in the produced sentence and in each reference, using a map from token slices to counts.
2. For each produced n-gram it takes the largest reference count, caps the produced count at it, and adds the capped count to the matched total. The produced count goes to the total.
3. `bleu` sums the logarithms of the matched over total ratios across orders, divides by the number of orders, adds the penalty, and exponentiates.
4. `rougeLongest` runs the standard longest-common-subsequence table row by row over the produced tokens.
5. `editDistance` runs the standard dynamic program over the two sequences, one produced token at a time.

## Negative Logic (Prohibited Paths)

- Do NOT average sentence scores. Sum the counts over the corpus, then score the sums.
- Do NOT smooth a zero n-gram count. A zero match gives a zero BLEU.
- Do NOT accept a sentence without a reference.
- Do NOT divide by zero reference tokens. `wordErrorRate` refuses a corpus whose references hold no token.

## Edge Cases

- A produced sentence shorter than an order contributes no n-grams of that order.
- A sentence that matches its reference exactly, with at least one n-gram of every order, gives a BLEU of one.
- A word error rate above one means more edits than reference tokens.
- `rouge` with no shared n-gram answers zero for all three values.

## Depth

DEPTH DEEP. The n-gram counting, the corpus sums, the brevity penalty, the longest-common-subsequence table, and the edit distance live here. Deletion test: the summary metrics would each repeat the tokenization, the counting, and the division of corpus sums.

## Grill Log

- **Q:** Why do scores over a corpus divide summed counts? **A:** The module doc states that a corpus score divides summed counts and never averages per-sentence scores. _Rationale:_ `compare` adds counts, and `bleu` reads the sums. **RESOLVED**
- **Q:** Why is BLEU zero when one order has no match? **A:** The geometric mean has no value when a precision is zero, and the function returns zero before taking any logarithm. The module doc states that nothing is smoothed. _Rationale:_ no smoothing is applied anywhere in the module. **RESOLVED**
- **Q:** How is the reference length chosen for the brevity penalty? **A:** `closest` takes the reference whose length is nearest the produced length, and the shorter of two equally near references. _Rationale:_ the field comment states that rule. **RESOLVED**

## Referenced by

[[test/Kit/MetricReferenceTest]]
