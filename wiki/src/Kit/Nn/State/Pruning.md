---
type: module
unit: nn
tier: State
source: src/Kit/Nn/State/Pruning.pudu
---

# `Kit.Nn.State.Pruning`

Unstructured magnitude and random pruning, structured row-wise $L_p$ pruning, custom mask application, the rule that turns a pruned fraction into a count, and Linear+BatchNorm inference weight fusion through one shared fold.

## Exports

- `PrunedResult`, `FusedWeights`
- `pruneCount`, `lowestMask`
- `customFromMask`, `l1Unstructured`, `randomUnstructured`, `lnStructured`
- `foldNorm`, `fuseLinearBnWeights`

## Governance

- `pruneCount` gives the number of entries that a fraction names. It rounds `amount * total` to the nearest whole number, with ties going to the even number, so 0.29 of 100 entries is 29. It refuses NaN and any fraction outside `[0, 1]` with `InvalidArgument`.
- `lowestMask` drops the `count` lowest scores. Each dropped score zeroes a run of consecutive entries, and the mask takes the shape of the parameter.
- `randomUnstructured` draws one uniform value per weight and drops the `pruneCount` lowest draws through `lowestMask`. It prunes exactly the asked count.
- `foldNorm` is the one fusion path. It refuses a weight with fewer than two axes, and a non-positive or NaN `eps`, with `InvalidArgument`. It refuses a bias, mean, variance, scale, or shift whose shape is not `[out]`, with `ShapeMismatch`. It refuses a running variance whose sum with `eps` is not positive, and the message names the negative variance.
- `l1Unstructured` and `lnStructured` pass their masks to `customFromMask`, which refuses a mask whose shape differs from the parameter with `ShapeMismatch`.

### Governance

- Row norms read `Elementary.power`, so an undefined weight gives an undefined norm.

## Grill Log

- **Q**: Why place pruning and BN weight fusion in the `State` tier?
  **A**: Both operate directly on parameter tensors without depending on layer forward passes or autograd tapes.
- **Q**: How many weights does 0.29 of 100 prune?
  **A**: 29. The product is rounded to the nearest whole number, with ties to even, before the lowest entries are dropped. **RESOLVED**
- **Q**: Is a NaN fraction accepted by `pruneCount`?
  **A**: No. The check `!(amount >= 0.0 && amount <= 1.0)` is true for NaN, so the call is refused. **RESOLVED**
- **Q**: Does `randomUnstructured` prune the asked count?
  **A**: Yes, exactly. `lowestMask` drops the first `count` ranked entries by position, so ties among the draws cannot change the count. **RESOLVED**
- **Q**: Is a NaN epsilon accepted by fusion?
  **A**: No. `foldNorm` refuses `!(eps > 0.0)`, which is true for NaN. **RESOLVED**
- **Q**: Does fusion refuse statistics of the wrong length?
  **A**: Yes. `foldNorm` requires the bias, running mean, running variance, scale, and shift to each have shape `[out]`, and refuses any other shape with `ShapeMismatch`. **RESOLVED**

## Referenced by

- [[src/Kit/Nn/README]]
- [[src/Kit/Nn/Layers/GradClipExt]]
- [[src/Kit/Nn/State/Utils]]
- [[test/Kit/ModuleSurfaceTest]]
- [[test/Kit/UndefinedArgumentTest]]
