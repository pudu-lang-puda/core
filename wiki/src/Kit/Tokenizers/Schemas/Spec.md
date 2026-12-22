---
type: module
path: "@root/src/Kit/Tokenizers/Schemas/Spec.pudu"
fidelity: Active
subsystem: "[[Tokenizers]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, tokenizers, schemas, validation]
---

# Spec (Schemas)

> `@Kit.Tokenizers.Schemas.Spec`: dedicated validation schema for `VocabSpec`.

## Interface

### Signatures

```pudu
export fn vocabSpecSchema() -> Validator.Validator[VocabSpec]
export fn validateSpec(spec: &VocabSpec) -> Validation.ValidationResult
export fn enforceSpec(spec: VocabSpec) -> Fallible[VocabSpec]
```

### Governance

- `TOK0101`: the vocabulary has at least one token.
- `TOK0102`: the `unkToken` exists in the vocabulary.
- `TOK0103`: a unigram tokenizer has one log-probability score per vocabulary token.
- `validateSpec` reports the result. `enforceSpec` refuses a failing specification at the tokenizer boundary.

### Linkage

- **Requires:** [[src/Kit/Tokenizers/Models/Subword]] (`VocabSpec`), `Kit.Core.Validation.Rules`, `Kit.Core.Validation.Provider`, `Kit.Core.Errors.Error`.
- **Consumed by:** the tokenizer boundary in [[src/Kit/Tokenizers/Models/Subword]].

## Grill Log

- **Q:** Why check the unknown token against the vocabulary?
  **A:** The rule names the `unkToken` requirement directly, so a tokenizer cannot fall back to a token it does not hold. _Rationale:_ the schema states that the unknown token must exist. _Rejected:_ checking it only when a word is unknown. **RESOLVED**
- **Q:** Why are unigram scores checked by count?
  **A:** A unigram tokenizer scores each token by its log-probability, so a count mismatch would misalign scores and tokens. _Rationale:_ the rule states one score per vocabulary token. _Rejected:_ checking only tokenizers that have scores. **RESOLVED**

## Referenced by

- [[src/Kit/Tokenizers/_MOC]]
