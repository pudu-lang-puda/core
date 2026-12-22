---
type: test
path: "@root/test/Kit/CompositeReferenceTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, tensor, sparse, autograd, layers, reference]
---

# CompositeReferenceTest

Qualification suite for composed tensor surfaces: sparse forms, complex pairs, copies and casts, symbolic sizes, images, scalars, scores, matrices, matrix derivatives, transformer stacks, gathered statistics, recorded losses, closed forms, adapter counts, and text graphs. The file holds one suite, `CompositeReference`, with one test. The test passes when a `Rules` schema accepts the collected facts: no claim is broken, and every refusal is made by name.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. Values are compared with the expected values written in the test, and the shapes must match exactly.

Matrix derivatives are checked two ways: an analytical Jacobian is compared with exact values, and a numerical Jacobian by central differences is compared within `1e-6`.

A refusal is checked by its message. The call must fail, and its message must contain the word shown. A call that is answered instead is listed as `accepted:` with its name.

## Claims

One row for each `Claim` in `claims()`.

| Claim | Checks |
| ----- | ------ |
| sparse forms | CSR and CSC tensors convert to and from dense values, COO entries coalesce, and a block CSC tensor keeps its column pointers, row indices, and values |
| complex pairs | `(1 + 2i)(3 - i)` equals `5 + 5i`, and a pair survives the trip through its interleaved real view |
| copies and casts | A transposed copy has its own strides, detached copies keep values, result dtypes and cast rules hold, and complex flags are read correctly |
| symbolic sizes | Integer, square root, min, max, sum, and range constraints on symbolic sizes equal their values |
| matrix derivatives | The analytical Jacobian of `x * x - x` equals its exact values, and the numerical Jacobian agrees with it |
| silent stacks | A transformer encoder and decoder whose output projections are zero reduce to their last normalization |
| the order of steps | An encoder layer reads every step, and a decoder layer reads only the steps before the one it answers |
| gathered statistics | Synchronized batch normalization from gathered means and deviations equals its reference, and lazy batch normalization materializes its channel count |
| recorded losses | Binary cross-entropy and cross-entropy with probability or index targets equal `ln 2` at equal logits |
| closed forms | Sinusoidal positions, logits and probabilities with an undefined entry, a reparameterized draw, the Gaussian divergence, and mean absolute error equal their closed forms |
| adapter counts | The LoRA alpha for each scaling rule, and the total, frozen, trainable, and adapter parameter counts, equal their reference values |
| text graphs | A text graph parses to its name, inputs, outputs, and node count, and a type comment parses to its argument and return types |
| images and padding | Bilinear and nearest resizes, center crops, bilinear and nearest upsampling, grid sampling at the identity, channel shuffles, and zero padding equal their reference values |
| scalars | Sign bits, copy signs, log-add-exp with infinities and undefined values, half-even rounding, binary scaling, and the log-gamma of five equal their reference values |
| scores | Thresholds of ranked scores, edit distances between words, and gradient unscaling keep finite grads and mark undefined grads as spoiled |
| matrices | The real Schur form of a triangular matrix gives its diagonal, and sparse resizes keep their entries and shape |

## Refusals

`accepted()` runs each call below. Each call must be refused, and its message must contain the word shown.

| Call | Word in message |
| ---- | --------------- |
| a sparse CSR column outside the shape | `out of bounds` |
| sparse CSR row offsets that decrease | `decreasing` |
| complex parts of two shapes | `shapes` |
| complex factors of two shapes | `shapes` |
| synchronized means without deviations | `together` |
| an undefined symbolic size | `finite` |
| a symbolic size below its bound | `below` |
| symbolic bounds that cross | `minVal <= maxVal` |
| a negative symbolic size | `non-negative` |
| a sinusoidal embedding of odd width | `even` |
| a lane slice that is not a multiple of eight | `multiples` |
| a lane slice past the end of the blob | `outside` |
| a sparse matrix smaller than its entries | `shrink` |
| eigenvalues of a rotation | `complex` |
| undefined ranked scores | `NaN` |
| a safetensors file without a header length | `header length` |
| a text graph without a header | `header` |
| a type comment without an arrow | `->` |

## Grill Log

- **Q:** Why are matrix derivatives checked two ways?
  **A:** The analytical Jacobian is compared with exact values, and the numerical Jacobian is an independent estimate from central differences. The two methods share no code, so an error in the derivative rule shows in the comparison. _Rejected:_ one method alone, which would share any error in the derivative rule. **RESOLVED**
- **Q:** Why do the silent stacks zero every branch except the last normalization?
  **A:** With the branches silent, each residual path carries its input unchanged. The output then equals the last normalization of the source, which has a closed form. _Rejected:_ comparing with a second run of the same stack. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
