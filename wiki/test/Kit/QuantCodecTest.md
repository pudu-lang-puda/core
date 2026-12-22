---
type: test
path: "@root/test/Kit/QuantCodecTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, kit, quantization, codec]
---

# QuantCodecTest

Qualification suite for the quantization codec. For int8, affine 4-bit, and NF4, every code equals the nearest code found by trying every code of the scheme. Double-quantized scales return within half a step, and inputs the codec cannot encode or decode are refused. The file holds one suite, `QuantCodec`, whose cases run in memory. A case passes when a `Rules` schema accepts the collected facts.

## Principle

The reference is exhaustive search. For each value, every code the scheme allows is turned into the level it stands for, using the scale and zero point of the value's block, and the closest level is the reference. The codec's choice is compared with that search, so the test does not reuse the codec's own rounding. Levels are compared at an absolute tolerance of `1e-12`.

## Checks

| Group | Check |
| ----- | ----- |
| Nearest | For int8, affine 4-bit, and NF4, each code is the nearest level of every value in a sample, with a full block of both signs, a block of one repeated value, a block of zeros, and a short last block |
| Halves | Values exactly halfway between two levels take the code the scheme's rule gives, halves away from zero for int8 and affine 4-bit |
| Signs | Int8 codes of values of either sign are mirror images of each other, with zero and negative zero both coded zero |
| Decode | Dequantized values equal the level their code stands for under the block's scale and zero point |
| Double quantization | Block scales restored from their 8-bit codes differ from the originals by no more than half a step of the compressed scales |
| Shape | A shape that the codes cannot fill is refused as `CorruptArtifact` |
| Codebook | A code outside the NF4 codebook is refused |
| Scales | Missing block scales are refused as `CorruptArtifact` |
| Finite | An undefined or infinite element is refused as `InvalidArgument` before encoding |

## Scope

- The codec is in [[src/Kit/Quantization/Engine/Codec]].
- The scheme kinds and the NF4 codebook are in [[src/Kit/Quantization/Schemes/Types]].
- The tensors are in [[src/Kit/Tensor/Storage/Tensor]].

## Grill Log

- **Q:** Why compare against exhaustive search rather than a known formula?
  **A:** The claim is that each code is the nearest one the scheme offers, and that is what an exhaustive search checks directly. A formula would restate the rule the codec uses, so an error in that rule would be copied into the reference. _Rationale:_ the reference is independent of the rounding rule. _Rejected:_ expected codes from the same rounding, which would share its faults. **RESOLVED**
- **Q:** Why include halves, a short block, and a block of equal values?
  **A:** Halves are where the rounding rule matters. A short last block tests the spread of scales over a partial block. A block of equal values has a scale of zero, which the codec replaces by one. _Rationale:_ these are the inputs where an encoder can fail without the ordinary sample showing it. _Rejected:_ random values alone, which rarely land on a half. **RESOLVED**
- **Q:** Why refuse corrupt codes and scales instead of checking them only in the sample?
  **A:** Decoding a damaged tensor must not return a tensor of the wrong shape or values from the wrong block. The refusals are tested with shapes and codes that the scheme cannot produce. _Rationale:_ damage is reported by name. _Rejected:_ trusting decoded input. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Quantization/Engine/Codec]]
