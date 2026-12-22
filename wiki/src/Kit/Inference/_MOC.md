---
type: moc
path: "@root/src/Kit/Inference"
tags: [moc, inference]
---

# Inference unit

Inference in the configuration, schema, sampling, cache, batching, engine, and serving tiers.

- [[Config/Generation]]: `DecodeStrategy` and `GenerationConfig` for autoregressive decoding.
- [[Schemas/Generation]]: Dedicated validation schema for `GenerationConfig`.
- [[Sampling/Sampler]]: Repetition penalty, allowed-token masking, temperature, top-k, top-p, and seeded sampling.
- [[Sampling/Pattern]]: Sets of texts from regular expressions, refusing forms that have no meaning for whole texts.
- [[Sampling/Automaton]]: Patterns as byte tables of states, with dead states removed.
- [[Sampling/Guide]]: The tokens that keep a text within a pattern, with the end token where the text is complete.
- [[Sampling/Shape]]: The JSON texts that a JSON schema allows, as a pattern, refusing keywords it cannot honour.
- [[Engine/Generator]]: Prefill and cached decoding, streaming, guided generation, beam search, and speculative decoding.
- [[Cache/Prefix]]: Block-hashed LRU prefix cache with bounded capacity.
- [[Batching/Scheduler]]: Continuous dynamic batching with token-budget admission.
- [[Serving/Production]]: Pruning, distillation loss, latency summaries, drift detection, and rollout.
