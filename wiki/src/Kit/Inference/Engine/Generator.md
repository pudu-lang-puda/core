---
type: module
path: "@root/src/Kit/Inference/Engine/Generator.pudu"
fidelity: Active
subsystem: "[[Inference]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, inference, generation, speculative, beam-search]
---

# Generator

> `@Kit.Inference.Engine.Generator`: prefill + incremental KV-cache decode, streaming callbacks, cancellation, beam search, speculative decoding, and guided generation.

## Generation with carried state

### Signatures

```pudu
export fn generateWith[S](modelCfg: &ModelConfig, weights: &Store, promptIds: &Array[Int], genCfg: GenerationConfig, state: S, step: fn(S, Int) -> Fallible[(S, Bool)]) -> Fallible[(GenerationResult, S)]
```

### Governance

- `generateWith` generates tokens and carries `state` from each token to the next. The caller gets the last state back, so a receiver needs no shared cell.
- `state` is the value before the first token. `step` gets the state and the token, and returns the next state and whether another token is wanted. Its error ends the generation.
- The last token is not read back by the model, since nothing follows it. This saves one forward pass per answer.

## Guided generation

### Signatures

```pudu
export type GuidedResult = { result: GenerationResult, complete: Bool }

export fn generateGuided(modelCfg: &ModelConfig, weights: &Store, promptIds: &Array[Int], genCfg: GenerationConfig, guide: &Guide, onToken: TokenCallback) -> Fallible[GuidedResult]
```

### Governance

- `generateGuided` chooses each token only among those that `Guide` permits. The end token of the guide ends the text, and it is permitted only where the text is complete.
- `complete` is true when the text ends at a complete place in the pattern. A token limit or a cancelled callback can leave it false.
- `generate` shares the same loop with a fixed list of allowed tokens, so its results are unchanged.

### Linkage

- **Requires:** [[src/Kit/Inference/Sampling/Guide]], [[src/Kit/Inference/Sampling/Sampler]].

## Grill Log
- **Q:** Why carry state through `generateWith` rather than update a mutable cell in the callback?
  **A:** The state passes from token to token, so the receiver reads what it needs without a shared cell. A shared cell would need its own lock, and the generation would then depend on the order of the writes. _Rationale:_ the state stays with the generation that made it. _Rejected:_ a mutable cell captured by the callback. **RESOLVED**
- **Q:** How does speculative decoding preserve exact target model distribution in greedy mode?
  **A:** Draft proposes `k` tokens; target runs one batched forward pass over all `k` draft tokens; every prefix token matching target argmax is accepted, followed by the first target correction token, stopping immediately when `eosTokenId` is emitted. _Rationale:_ mathematically lossless acceleration with EOS parity across `generate`, `beamSearch`, and `speculativeDecode`. _Rejected:_ unverified draft emission or ignoring `eosTokenId`. **RESOLVED**
- **Q:** How does `beamSearch` handle beams that emit `eosTokenId` before `maxNewTokens`?
  **A:** Completed beams are moved to a `finished` pool rather than expanded further, and the final best sequence is chosen across both `finished` and `active` beams. _Rationale:_ prevents post-EOS token pollution while comparing finished and open hypotheses fairly. _Rejected:_ continuing to expand EOS-terminated beams. **RESOLVED**
- **Q:** How does guided generation stop only at a complete text?
  **A:** The guide's end token is permitted only where the pattern accepts, and it ends the loop after it is emitted. _Rationale:_ the text cannot end part way through its pattern. _Rejected:_ ending on the configured end-of-sequence token alone. **RESOLVED**

## Referenced by
[[test/Kit/InferenceTest]] · [[test/Kit/IssueRegressionTest]] · [[test/Kit/GuidedGenerationTest]] · [[src/Kit/Inference/Sampling/Guide]] · [[src/Kit/Serving/Answers/Desk]]
