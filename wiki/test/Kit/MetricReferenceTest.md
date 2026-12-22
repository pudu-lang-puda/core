---
type: test
path: "@root/test/Kit/MetricReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, training, metrics, classification, ranking, residuals, text]
---

# MetricReferenceTest

Qualification suite for the evaluation metrics. Classification, ranking, regression, and text metrics must match independently computed values, and inputs without a defined metric must be refused. The file holds one suite, `MetricReference`, with one test case, "metrics match independent values". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each measured number is one `Case` record with a name, the measured value or its failure, and the expected value. A case passes when the measured value differs from the expected value by less than `1e-12`. A case that fails outright is reported with its failure message.

The classification table is gathered in three uneven batches, two of them merged, so the run also checks that batches merge to the same result as all rows at once. The residuals are gathered in two batches.

## Cases

| Group | Cases |
| ----- | ----- |
| Classification averages | Macro precision, recall, and F1; weighted precision, recall, and F1; micro F1 |
| Classification scores | Balanced accuracy, correlation, a class that is the only positive, top-one and top-two accuracy, log loss, and calibration error |
| Ranking | Area under the curve, average precision, and a ranking with one shared score |
| Regression | Mean squared, root mean squared, mean absolute, and determination |
| Text | Corpus BLEU over two references, the brevity penalty, ROUGE-2 F1, longest-common-subsequence F1, and word error rate |

The expected values come from closed forms or from hand computation. The classification table has ten decisions over four classes.

## Refusals

`acceptedCalls` runs fourteen calls that must be refused. A call that is accepted is listed as a failure.

| Call | Refusal |
| ---- | ------- |
| A confusion table with no class | Refused. |
| An observed class outside the table | Refused. |
| A summary of an empty table | Refused. |
| More top ranks than classes | Refused. |
| A true class outside the classes | Refused. |
| Calibration with no bin | Refused. |
| A ranking with one kind of label | Refused. |
| Average precision with no relevant row | Refused. |
| A ranking with an undefined score | Refused. |
| A ranking with fewer scores than labels | Refused. |
| Determination of constant targets | Refused. |
| An n-gram order of zero | Refused. |
| A sentence with no reference | Refused. |
| A word error rate with an empty reference | Refused. |

## Rules

The rules are built by `Rules.schema` over the `MetricFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `wrong` | `wrong` | Every metric has its reference value. |
| `accepted` | `accepted` | Every input without a defined metric is refused. |

## Diagnostic

Each wrong value is written as the case name with the value it answers. Each accepted refusal is written as the name of the call. A case that fails outright writes its failure message.

## Scope

- Classification and its averages are in [[src/Kit/Training/Metrics/Classification]], with the record it returns from [[src/Kit/Training/Metrics/Eval]].
- Ranking is in [[src/Kit/Training/Metrics/Ranking]], residuals in [[src/Kit/Training/Metrics/Residuals]], and text in [[src/Kit/Training/Metrics/Text]].
- The tensors of the calibration and top-k cases come from [[src/Kit/Tensor/Storage/Tensor]].

## Grill Log

- **Q:** Why is the classification table built from uneven batches and then merged?
  **A:** A metric over merged batches must equal the metric over all rows at once, and uneven batches test that the merge adds counts exactly. _Rationale:_ the table is the only state, so merging is the claim. **RESOLVED**
- **Q:** Why does the one-positive-class case count a class-two prediction of class one as a false positive?
  **A:** The binary report treats class one as positive and every other class as negative. The case checks that class two predicted as one lowers precision. _Rationale:_ the evaluation contract scores class one against every other class. **RESOLVED**
- **Q:** Why are the expected values given as numbers rather than computed in the test?
  **A:** A number computed by the same code under test would not catch a shared fault. Values from closed forms or hand computation are independent. _Rationale:_ the claim is agreement with independent values. **RESOLVED**
- **Q:** Why does the text case use the corpus form over two sentences?
  **A:** Corpus BLEU divides summed counts, so it differs from the average of the two sentence scores. The case checks the corpus form. _Rationale:_ the text module's contract is that corpus scores divide summed counts. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Training/Metrics/Classification]]
- [[src/Kit/Training/Metrics/Ranking]]
- [[src/Kit/Training/Metrics/Residuals]]
- [[src/Kit/Training/Metrics/Text]]
