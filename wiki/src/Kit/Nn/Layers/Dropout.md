---
type: module
path: "@root/src/Kit/Nn/Layers/Dropout.pudu"
fidelity: Active
subsystem: "[[Neural primitives]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [module, nn, layers, dropout]
aliases: [Dropout, Kit.Nn.Layers.Dropout]
---

# Dropout

> `@Kit.Nn.Layers.Dropout`: inverted dropout with stream-threaded masks.

## Purpose

Builds a parameter-free dropout module and exposes the mask application shared with attention. During training each element is kept with probability `1 - rate` and scaled by `1 / (1 - rate)`, so the expected value is unchanged and evaluation needs no rescaling. Masks come from the pass's seeded stream and the advanced stream is returned on the pass; in evaluation or at rate zero the input passes through untouched.

## Interface

### Signatures

```pudu
export fn create(name: Str, rate: Float64) -> Result[Module, KitError]
export fn apply(pass: &Pass, input: &Var, rate: Float64) -> Result[(Pass, Var), KitError]
```

### Governance

- `rate` must be finite and lie in `[0, 1)`; values outside fail with `InvalidArgument`.
- `apply` returns the input unchanged when the pass has evaluation settings or `rate == 0`, consuming no random draws.
- In training, `apply` draws one uniform in `[0, 1)` per element from `pass.stream`, writes `1 / (1 - rate)` when the draw is below `1 - rate` and zero otherwise, records the mask as a constant variable, records multiplication with the input, and returns the advanced stream with the updated tape.
- Dropout has no parameters and an empty store.

### Linkage

- **Requires:** [[Kit]], [[Arith]], [[Tape]], [[Tensors]], [[Stream]], [[Create]], [[Error]].
- **Consumed by:** [[Attention]] (dropout on attention scores) and callers building sequential models.

## Algorithm

1. `create` validates the rate and builds an empty-store module whose step calls `apply`.
2. `apply` checks the rate, checks training and rate, and returns early when either skips dropout.
3. Otherwise it reads the input element count, allocates a value array, and loops drawing `Stream.uniform` per element, filling keep scale or zero; the stream state advances by each draw.
4. It builds a mask tensor with the input shape and dtype, wraps it as a constant variable, records `Arith.multiply`, and returns the pass with the advanced stream and updated tape.

## Negative Logic (Prohibited Paths)

- Do NOT draw random numbers during evaluation; evaluation must be deterministic and consume no stream.
- Do NOT leave scaling absent; inverted dropout scales during training so evaluation is the identity.
- Do NOT mark the mask tracked; its gradient is zero and it is piecewise constant.
- Do NOT accept `rate == 1`; the keep probability would be zero and the scale infinite.

## Edge Cases

- An empty tensor consumes no draws and keeps the stream unchanged.
- Rate zero and evaluation paths return the same variable and pass unchanged.
- A seed fixes the mask exactly; the same seed and rate produce the same mask for the same shape.

## Depth

DEPTH MODERATE. Mask generation, stream threading, evaluation bypass, and scaling live here. Deletion test: attention and callers would each write their own random mask loop.

## Grill Log

- **Q:** Why store the mask as a constant variable? **A:** Dropout is a linear scaling with a piecewise-constant coefficient. _Rationale:_ the gradient is the scaled incoming gradient, exact through constant multiplication. _Rejected:_ a dedicated dropout op and rule. **RESOLVED**
- **Q:** Why use inverted scaling? **A:** Evaluation becomes the identity. _Rationale:_ no separate inference path or rescaling state. _Rejected:_ scaling at evaluation time. **RESOLVED**

## Variants

- Rejected: structured or channel dropout; elementwise inverted dropout satisfies the layer contract.

## Referenced by

[[Attention]] · [[Kit.NnTest]]
