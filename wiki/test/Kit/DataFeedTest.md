---
type: test
path: "@root/test/Kit/DataFeedTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, data, loader, sampler, collate, feed, augment]
---

# DataFeedTest

Qualification suite for data feeding. Samplers, collation, batches prepared on threads, and random image changes must hold their stated claims, and settings that cannot work must be refused. The file holds one suite, `DataFeed`, with one test case, "data is fed as asked". That case passes when a `Rules` schema of two rules accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name and a boolean that is true when the claim holds. A claim that fails outright is reported with its failure message. Each refused setting is one call that must return an error. A call that is accepted is listed as a failure.

## Claims

| Group | Claims |
| ----- | ------ |
| Samplers | A large shuffle finishes; weights set how often rows are drawn; classes are drawn alike; classes are spread over batches; replicas share the rows; rows of like length meet |
| Collation | Short rows are padded |
| Dataset | Datasets join and reorder |
| Feed | Threads keep the order; failures end the feed |
| Image changes | Crops are windows; flips follow their chance; a rectangle is erased; brightness and contrast vary; bands are masked |
| Batch changes | Labels follow the mixture |
| Chains | Changes chain |
| Distributions | Gamma and beta draws have their moments |

The feed claims check that the consumer sees batches in pass order whatever the worker count, and that a failing preparation or a failing fold stops the pass with its message.

## Rules

The rules are built by `Rules.schema` over the `FeedFacts` record.

| Rule | Field | Passes when |
| ---- | ----- | ----------- |
| `broken` | `broken` | Every claim about feeding data holds. |
| `accepted` | `accepted` | Every setting that cannot work is refused. |

## Diagnostic

A claim that does not hold is written as `not so:` followed by its name. A claim that fails outright is written with its name and failure message. An accepted setting is written with the name of the call.

## Scope

- Samplers are in [[src/Kit/Data/Loader/Sampler]], collation in [[src/Kit/Data/Loader/Collate]], and the threaded pass in [[src/Kit/Data/Loader/Feed]].
- Image and batch changes are in [[src/Kit/Data/Pipeline/Augment]].
- Dataset joins and reorders are in [[src/Kit/Data/Loader/Dataset]].
- The draws behind gamma and beta are in [[src/Kit/Random/Sources/Sampling]].

## Grill Log

- **Q:** Why check that the feed gives the same batches for every worker count?
  **A:** The worker count is a speed setting, so a change in the batches would be a defect. _Rationale:_ the claim is order and content, not timing. _Rejected:_ checking only the number of batches. **RESOLVED**
- **Q:** Why check the moments of the gamma and beta draws rather than single values?
  **A:** A single draw cannot show that a sampler has the right law, but its mean and variance can. _Rationale:_ the claim is the law, so moments are the evidence. _Rejected:_ comparing one fixed draw. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Data/Loader/Sampler]]
- [[src/Kit/Data/Loader/Collate]]
- [[src/Kit/Data/Loader/Feed]]
- [[src/Kit/Data/Pipeline/Augment]]
