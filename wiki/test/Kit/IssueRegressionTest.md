---
type: test
path: "@root/test/Kit/IssueRegressionTest.pudu"
fidelity: Active
subsystem: "[[Kit]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, regression]
---

# IssueRegressionTest

> Fact-record regression suite verifying EOS parity across decoders, dataset splitting and epoch shuffling, feature store monotonicity, UTF-8 FNV64 hashing, tokenizer truncation and byte-level encoding, GGUF 64-bit validation, sampler NaN/allowlist refusal, prefix cache collision rejection, ringAllReduce Max, power edge cases, and RFC-4180 CSV parsing.

## Referenced by
[[src/Kit/Inference/Engine/Generator]] · [[src/Kit/Inference/Cache/Prefix]] · [[src/Kit/Data/Loader/Dataset]]
