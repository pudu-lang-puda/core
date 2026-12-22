---
type: test
path: "@root/test/Kit/FamilyRulesTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, arch, transformer, family, refusal]
---

# FamilyRulesTest

> `@Test.Kit.FamilyRulesTest`: a family runs only under its own rules, and every case the shared code cannot compute is refused.

## Principle

The suite checks that a family without language model rules is refused, that a missing bias is refused, and that a context past `maxSeqLen` is refused. It checks the device path against the host path for the families it supports, and it checks that the device path refuses the families it does not implement. Each case is a fact record checked by a `Rules` schema, so a refusal and an accepted value are both named in the expected column.

## Cases

| Unit | Function | Case | Expected |
| ---- | -------- | ---- | -------- |
| [[src/Kit/Arch/Language/Transformer]] | `familySpec`, `initWeights`, `forward` | A vision family is given to each. | All three are refused with `UnsupportedOperation`. |
| [[src/Kit/Arch/Language/Transformer]] | `initWeights`, `forward` | A family with query, key, and value biases whose store lacks one bias. | The missing bias is refused. |
| [[src/Kit/Arch/Language/Transformer]] | `enforceContext` | A context of `maxSeqLen + 1` tokens in one call. | Refused with `OutOfBounds`. |
| [[src/Kit/Arch/Language/Transformer]] | `forwardHidden` | The same overlong context through the KV cache, in steps. | Refused with `OutOfBounds` when the total passes `maxSeqLen`. |
| [[src/Kit/Arch/Language/Transformer]] | `enforceContext` | A context of exactly `maxSeqLen` tokens. | Accepted. |
| [[src/Kit/Models/Schemas/Config]] | `validateConfig` | `maxSeqLen` set to 0. | Refused by `MDL0107`. |
| [[src/Kit/Arch/Language/RuntimeForward]] | `forwardLastLogitsWithRuntime` | A Gemma store on the device path. | Refused with `UnsupportedOperation`. |
| [[src/Kit/Arch/Language/RuntimeForward]] | `forwardLastLogitsWithRuntime`, `forwardHiddenWithRuntime` | A Llama store and a Mistral store, each against the host path. | The logits agree within `1e-4`. |
| [[src/Kit/Arch/Language/RuntimeForward]] | `forwardHiddenWithRuntime` | A Mistral context longer than its 4096-token window. | Refused with `UnsupportedOperation`. |

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Arch/Language/Transformer]]
- [[src/Kit/Arch/Language/RuntimeForward]]
- [[src/Kit/Models/Schemas/Config]]
