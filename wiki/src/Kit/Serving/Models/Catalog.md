---
type: module
path: "@root/src/Kit/Serving/Models/Catalog.pudu"
fidelity: Active
subsystem: "[[Applications]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, serving, models, catalog, adapters]
aliases: [Catalog, Kit.Serving.Models.Catalog]
---

# Catalog (Models)

> `@Kit.Serving.Models.Catalog`: the models that a server offers, their codecs, and the weights each request uses.

## Purpose

Holds the models that a server answers with. Each served model has a name, a configuration, its weights, a codec, the tokens that end an answer, and the named adapters that may be merged into its weights. The catalog checks the set once, when it is built. It then gives the weights for each request, with an adapter merged when the request asks for one.

## Interface

### Signatures

```pudu
export type Codec = { encode: Mapper[Str, Fallible[Array[Int]]], talk: Mapper[Array[Message], Fallible[Array[Int]]], words: Mapper[Array[Int], Fallible[Str]] }
export type ServedModel = { name: Str, config: ModelConfig, weights: Store, codec: Codec, ends: Array[Int], adapters: Array[(Str, LoraBundle)] }
export type Choice = { name: Str, model: ServedModel, adapter: Option[LoraBundle] }
export type Catalog = { choices: Array[Choice] }

export fn published(tokenizer: Published, format: ChatFormat) -> Codec
export fn catalog(models: &Array[ServedModel]) -> Fallible[Catalog]
export fn find(held: &Catalog, name: Str) -> Option[Choice]
export fn listed(held: &Catalog) -> Array[Listed]
export fn weightsOf(choice: &Choice) -> Fallible[Store]
```

### Governance

- `Codec.encode` turns a text into tokens. `talk` turns a list of messages into tokens in the chat format. `words` turns tokens back into text.
- `published` builds a codec from a published tokenizer and a chat format.
- `ServedModel.adapters` holds named bundles. `catalog` makes one `Choice` for each model, with no adapter. It makes one more `Choice` for each adapter name. That choice has the same model and carries the bundle.
- `catalog` refuses with `InvalidArgument` an empty list of models, an empty name, and a name used twice among the models and the adapters.
- `catalog` refuses an adapter whose parameter the model does not have, with `InvalidArgument`. It refuses an adapter whose factors do not fit the parameter, with `ShapeMismatch`. The parameter must be two-dimensional. Factor `a` must be `[rows, rank]` and factor `b` must be `[rank, columns]`.
- `find` returns the choice with the name, or `None`. `Desk.prepare` turns `None` into `UnknownModel`.
- `listed` returns one entry for each choice. An adapter's entry names its base as `parent`. A model's entry has `parent` set to `None`.
- `weightsOf` returns the base weights for a choice with no adapter. For an adapter it merges every factor pair of the bundle into a new store. Only the named parameters change. Every other entry is shared with the base. Each merged weight is cast back to the dtype it had. The base is never changed.

### Decision

Merging in place was rejected. Each merge rounds the merged weights when the dtype is narrow. A merge in place would then add its rounding to the base, and later requests would start from a base that had drifted. A new store per merge keeps the base exact. The desk keeps the last merged store, so a run of requests for one adapter merges once.

### Linkage

- **Requires:** [[src/Kit/Core/Errors/Error]] (`Fallible`, `InvalidArgument`, `ShapeMismatch`), [[src/Kit/Core/Functions/Callback]] (`Mapper`), `ModelConfig` from `Kit.Models.Config.Spec`, [[src/Kit/Nn/State/Store]] (`Store`), [[src/Kit/Peft/Adapters/Lora]] (`LoraAdapter`, `LoraBundle`, `merge`), [[src/Kit/Serving/Protocol/Reply]] (`Listed`), [[src/Kit/Tensor/Storage/Tensor]], [[src/Kit/Tokenizers/Pipeline/Chat]] (`ChatFormat`, `Message`), and [[src/Kit/Tokenizers/Pipeline/Published]] (`Published`).
- **Consumed by:** [[src/Kit/Serving/Answers/Desk]] (`find`, `weightsOf`), [[src/Kit/Serving/Http/Server]] (`open`, and the model list through `listed`), and the test [[test/Kit/ServingTest]].

## Algorithm

1. `published` builds a `Codec` from the tokenizer's encode and decode, and the chat format.
2. `catalog` builds the choices in order. For each adapter it checks the parameter and the factor shapes against the model's weights. Then it checks every name for emptiness and for a repeat.
3. `find` returns the first choice with the name.
4. `listed` maps each choice to a `Listed` record.
5. `weightsOf` copies the base store. For each factor pair in the bundle it computes the merged value in the parameter's own dtype, and replaces that parameter in the copy.

## Negative Logic (Prohibited Paths)

- Do NOT merge an adapter into the base store in place. See the decision.
- Do NOT widen a merged weight to a larger dtype. The weight keeps its dtype.
- Do NOT copy the weights that the adapter does not change. They are shared.
- Do NOT accept an adapter whose parameter is not in the model.

## Edge Cases

- Two models with the same name are refused by `catalog`, and the message names the name.
- A model with no adapters gives its base store from `weightsOf`.
- An adapter whose bundle targets two parameters changes exactly those two. Every other entry is the same object as in the base store.

## Depth

DEPTH DEEP. The catalog is the one place where names, codecs, and adapters are paired with the weights. Deletion test: without this module, each request would find its model, merge its adapter, and pick its codec on its own. Two requests could then see two different bases.

## Grill Log

- **Q:** Why check the catalog when it is built and not per request?
  **A:** A bad set of models is a setup fault. Checking it once means a request never meets a broken catalog. _Rationale:_ the checks run once, before the server opens. **RESOLVED**
- **Q:** Why merge into a new store and not into the base?
  **A:** A merge rounds its results when the dtype is narrow. Repeated merges into the base would add rounding each time, so the base would drift from its published values. _Rationale:_ the base stays exact, as the test checks. _Rejected:_ merging and unmerging in place. **RESOLVED**
- **Q:** Why share the weights that an adapter does not change?
  **A:** Copying them would double the memory for each request that uses an adapter. _Rationale:_ only the targets change, so only the targets are new. **RESOLVED**
- **Q:** Why keep the weights' dtype after a merge?
  **A:** A dtype change would change the model's arithmetic for every later step. _Rationale:_ the merged weight behaves like the weight it replaces. **RESOLVED**

## Referenced by

- [[src/Kit/Serving/Answers/Desk]]
- [[src/Kit/Serving/Http/Server]]
- [[test/Kit/ServingTest]]
