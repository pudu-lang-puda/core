---
type: module
path: "@root/src/Kit/Peft/Config/Lora.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, lora, config]
---

# Lora (Config)

> `@Kit.Peft.Config.Lora`: `LoraConfig` with rank `r`, scaling `alpha`, a scaling rule, target suffixes, and base freeze toggle.

## Purpose

Holds the settings of a low-rank adapter. The scaling rule decides how the rank enters the scale. Every other module reads the scale through `scaling` or through the alpha that `adapterAlpha` gives, so none of them needs to know the rule.

## Interface

### Signatures

```pudu
export type LoraConfig = { rank: Int, alpha: Float64, rule: ScalingRule, targetSuffixes: Array[Str], freezeBase: Bool, seed: Int } derives Show, Ord, Encode, Decode
export type ScalingRule = PerRank | PerRootRank
export fn scaling(config: &LoraConfig) -> Float64
export fn adapterAlpha(config: &LoraConfig) -> Float64
```

### Governance

- `rule` has no default. A config that does not name a rule is refused when it is decoded, and a constructed config must set it.
- `PerRank` gives the scale `alpha / rank`. `PerRootRank` gives `alpha / sqrt(rank)`.
- `scaling(config)` answers the scale of the rule. It is the scale that the forward pass, the merge, the gradient, and the saved record all use.
- `adapterAlpha(config)` answers the alpha an adapter stores, so that `alpha / rank` of the adapter equals `scaling(config)`. For `PerRank` it is `alpha`. For `PerRootRank` it is `alpha * sqrt(rank)`.

### Rule table

The rule is a closed sum type, so its facts sit in a `const` table keyed by the enum. Each entry is a function of the rank that gives the factor that alpha is multiplied by. `PerRank` gives 1, and `PerRootRank` gives `sqrt(rank)`. Then `adapterAlpha = alpha * factor(rank)` and `scaling = adapterAlpha / rank`. The table is read once per call and never re-derived from a match chain.

### Linkage

- **Requires:** none beyond the language.
- **Consumed by:** [[src/Kit/Peft/Schemas/Lora]], [[src/Kit/Peft/Adapters/Lora]].
- **Test:** [[test/Kit/PreferenceAdapterTest]] checks both rules and the stored alpha.

## Algorithm

1. `adapterAlpha` reads the factor of the rule from the table and multiplies `alpha` by `factor(rank)`.
2. `scaling` divides `adapterAlpha` by `rank`.
3. For any rule, `adapterAlpha(config) / rank` equals `scaling(config)`.

## Negative Logic (Prohibited Paths)

- Do NOT add a default rule. A missing rule would change the scale of a saved adapter without notice.
- Do NOT write a match on the rule at each call site. Callers read `scaling` or `adapterAlpha`.
- Do NOT store `scaling` in the config. It is derived from `alpha`, `rank`, and the rule.

## Edge Cases

- A rank of one gives the same scale under both rules, because `sqrt(1) = 1`.
- A rank that is not positive is refused by the caller that builds the adapter, not here.

## Depth

DEPTH DEEP. One table holds the rule's facts. Deletion test: without this module, each adapter would compute its own scale, and a rule change would reach every caller.

## Grill Log

- **Q:** What is the effective LoRA scaling factor?
  **A:** `alpha / r` for the `PerRank` rule, and `alpha / sqrt(r)` for the `PerRootRank` rule. _Rationale:_ with `alpha / r` the update shrinks as the rank grows. The root rule keeps the size of the update as the rank grows. _Rejected:_ unscaled `A @ B`, which ignores the rank entirely. **RESOLVED**
- **Q:** Why is the rule a required field instead of a default?
  **A:** A default would silently change the scale of configs that do not name it, and of adapters saved under them. _Rejected:_ a default of `PerRank`, which would hide the choice. **RESOLVED**
- **Q:** Why is the stored alpha computed here and not at each use?
  **A:** Every forward pass, merge, gradient, and saved record reads `alpha / rank`. Computing the stored alpha once makes all of them agree without knowing the rule. _Rejected:_ a rule argument at each use. **RESOLVED**

## Referenced by
[[src/Kit/Peft/Schemas/Lora]] · [[src/Kit/Peft/Adapters/Lora]] · [[test/Kit/PreferenceAdapterTest]]
