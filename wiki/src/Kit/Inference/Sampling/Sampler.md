---
type: module
path: "@root/src/Kit/Inference/Sampling/Sampler.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, sampling]
---

# Sampler

> `@Kit.Inference.Sampling.Sampler`: repetition penalty, constrained token masking, temperature, top-k, top-p nucleus filtering, and seeded multinomial sampling.

## Purpose

The allowed-token mask is applied in one pass over the vocabulary, and tokens outside the allowed list receive no probability. Candidates with probability are sorted best first, with equal scores ordered by lower ID. When no permitted token has probability, `sampleNext` refuses with `InvalidArgument` instead of choosing one.

### Governance

- `logProbs` reads `Elementary.logSumExp`, so an undefined logit gives undefined log-probabilities for every token.

## Grill Log
- **Q:** How are structured-output token constraints applied?
  **A:** When `allowedTokens` is non-empty, every logit outside `allowedTokens` is set to negative infinity before softmax/sampling, and the allowed logits keep their values. The mask is one linear pass. _Rationale:_ guarantees grammar-valid token emission. _Rejected:_ post-hoc rejection sampling. **RESOLVED**
- **Q:** What happens when no permitted token has any probability?
  **A:** `sampleNext` refuses with `InvalidArgument` and a message that names the missing probability. _Rationale:_ a choice made from no probability would break the constraint silently. _Rejected:_ falling back to the highest logit. **RESOLVED**
- **Q:** How are candidates ordered?
  **A:** Candidates with probability are sorted by score, best first, and equal scores keep the lower token ID first. _Rationale:_ the order is fixed by the data, so sampling is repeatable. _Rejected:_ insertion sort over every token. **RESOLVED**

## Referenced by
[[src/Kit/Inference/Engine/Generator]]
