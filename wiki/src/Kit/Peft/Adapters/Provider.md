---
type: module
path: "@root/src/Kit/Peft/Adapters/Provider.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, peft, adapter, provider, generics, traits]
aliases: [AdapterProvider, Kit.Peft.Adapters.Provider]
---

# Provider (Peft Adapters)

> `@Kit.Peft.Adapters.Provider`: generic trait-keyed PEFT adapter provider (`ParameterAdapter`), type-level companions (`AdapterErrors`, `AdapterResults`), and uniform generic operations (`apply`, `merge`, `unmerge`, `mergeAll`, `unmergeAll`, `exportAll`, `verifyMergeParity`, `statsFor`).

## Purpose

Mirrors `Kit.Core.Validation.Provider` for parameter-efficient fine-tuning: every adapter family (`LoraAdapter`, and future DoRA/IA3/Prefix adapters) implements `ParameterAdapter`, while one scalable generic runtime path handles forward dispatch, store-wide merge/unmerge, merge-parity verification, parameter accounting, and batch serialization.

## Interface

```pudu
export template AdapterErrors[T] { FormErrors[T] }
export template AdapterResults[T, E = KitError] { ResultFields[T, E] }

export trait ParameterAdapter {
  fn adapterName(self: &Self) -> Str
  fn parameterCount(self: &Self) -> Int
  fn applyForward(self: &Self, x: &Tensor, baseWeight: &Tensor) -> Result[Tensor, KitError]
  fn mergeInto(self: &Self, baseWeight: &Tensor) -> Result[Tensor, KitError]
  fn unmergeFrom(self: &Self, mergedWeight: &Tensor) -> Result[Tensor, KitError]
  fn exportRecord(self: &Self) -> AdapterRecord
}

export fn apply[A: ParameterAdapter](adapter: &A, x: &Tensor, baseWeight: &Tensor) -> Result[Tensor, KitError]
export fn merge[A: ParameterAdapter](adapter: &A, baseWeight: &Tensor) -> Result[Tensor, KitError]
export fn unmerge[A: ParameterAdapter](adapter: &A, mergedWeight: &Tensor) -> Result[Tensor, KitError]
export fn mergeAll[A: ParameterAdapter](adapters: &Array[A], baseStore: &Store) -> Result[Store, KitError]
export fn unmergeAll[A: ParameterAdapter](adapters: &Array[A], mergedStore: &Store) -> Result[Store, KitError]
export fn exportAll[A: ParameterAdapter](adapters: &Array[A]) -> Array[AdapterRecord]
export fn verifyMergeParity[A: ParameterAdapter](adapter: &A, x: &Tensor, baseWeight: &Tensor, tol: Float64) -> Result[Float64, KitError]
export fn statsFor[A: ParameterAdapter](baseStore: &Store, adapters: &Array[A]) -> ParameterStats
```

## Grill Log

- **Q:** Why introduce a generic `ParameterAdapter` trait and `Provider` module instead of calling `Lora.*` functions directly everywhere?
  **A:** Mirrors `Kit.Core.Validation.Provider`: generic callers write against `ParameterAdapter` once, type-level templates (`AdapterErrors`, `AdapterResults`) project structured result surfaces, and new PEFT families plug in by implementing `ParameterAdapter` without duplicating store merge/unmerge, parity checks, or parameter accounting. **Status:** RESOLVED

## Referenced by
[[src/Kit/Peft/Adapters/Lora]] · [[test/Kit/TrainingDevTest]] · [[tools/TrainSmolLm2Lora]]
