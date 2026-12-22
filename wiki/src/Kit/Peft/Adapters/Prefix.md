---
type: module
path: "@root/src/Kit/Peft/Adapters/Prefix.pudu"
fidelity: Active
subsystem: "[[Fine-tuning]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, peft, prefix, adapters]
aliases: [Prefix, Kit.Peft.Adapters.Prefix]
---

# Prefix

> `@Kit.Peft.Adapters.Prefix`: learned prompt prefixes. A block of learned rows is put before the embeddings, and its positions are removed from the output.

## Purpose

A prefix is one learned parameter of shape `[length, width]`. The same rows go before every example's embeddings. `withoutPrefix` removes those positions from an output, so the remaining positions line up with the tokens.

## Interface

### Signatures

```pudu
export fn create(stream: &Stream, name: Str, length: Int, width: Int, dtype: DType) -> Fallible[(Stream, Store)]
export fn prepend(tape: &Tape, prefix: &Var, embedded: &Var) -> Taped[Var]
export fn withoutPrefix(tape: &Tape, output: &Var, length: Int) -> Taped[Var]
```

### Governance

- `create` answers the advanced random stream and a store with one parameter named `name`, of shape `[length, width]`. The parameter is drawn from a normal law with standard deviation `0.02`.
- `prepend` places the prefix rows before the time axis. The embeddings have shape `[time, width]` or `[batch, time, width]`. For the batched shape, the same prefix repeats for every example in the batch.
- `withoutPrefix` drops the first `length` positions of the time axis, which is the axis before the last. The output keeps the batch axis when one is present.
- `create` refuses a `length` or `width` below one with `InvalidArgument`.
- `prepend` refuses an embedding whose width is not the prefix width, and an embedding whose rank is not two or three, with `ShapeMismatch`. `withoutPrefix` refuses an output of rank below two with `ShapeMismatch`. It refuses a `length` below one, or not below the time extent, with `InvalidArgument`.

### Linkage

- **Requires:** [[src/Kit/Nn/State/Store]] (the parameter store), [[src/Kit/Autograd/Graph/Tape]].
- **Consumed by:** [[test/Kit/PreferenceAdapterTest]].

## Algorithm

1. `create` draws one `[length, width]` array from the stream with a normal law of standard deviation `0.02`. It stores the array under `name` in a new store and answers the advanced stream with the store.
2. `prepend` checks the width and the rank. For the batched shape it repeats the prefix along the batch axis, then joins the prefix and the embeddings along the time axis on the tape.
3. `withoutPrefix` checks that the rank is at least two, and that `length` is at least one and below the time extent. It slices the time axis from `length` to its end, on the tape.

## Negative Logic (Prohibited Paths)

- Do NOT drop prefix positions by value. `withoutPrefix` counts positions. A token equal to a prefix value would be lost by a value match.
- Do NOT give each example its own prefix. A prompt prefix is shared, and one parameter per example adds size with no purpose.

## Edge Cases

- `length` equal to the time extent leaves no position, and is refused by `withoutPrefix`.
- A `length` of one drops a single leading position.

## Depth

DEPTH MODERATE. Three functions with one shape rule each. Deletion test: callers would repeat the batch repetition and the position count, and the output alignment would be left to each caller.

## Grill Log

- **Q:** Why is the prefix shared across the batch instead of one per example?
  **A:** A prompt prefix is the same for every example. One shared parameter keeps the size fixed in the batch. _Rejected:_ a prefix per example, which adds parameters without a reason. **RESOLVED**
- **Q:** Why does `withoutPrefix` count positions instead of matching values?
  **A:** The output must line up with the tokens. A count is exact. A value match would drop real tokens that happen to equal a prefix value. _Rejected:_ dropping by value. **RESOLVED**
- **Q:** Why is the draw's standard deviation 0.02?
  **A:** A small scale keeps the starting prefix near zero, so it adds little to the embeddings before training. _Rejected:_ a unit scale, which would dominate the embeddings at the start. **RESOLVED**

## Referenced by

[[test/Kit/PreferenceAdapterTest]]
