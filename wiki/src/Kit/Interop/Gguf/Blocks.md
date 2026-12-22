---
type: module
path: "@root/src/Kit/Interop/Gguf/Blocks.pudu"
fidelity: Active
subsystem: "[[Interoperability]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, interop, gguf, blocks, quantization]
aliases: [Blocks, Kit.Interop.Gguf.Blocks]
---

# Blocks

> /** @Kit.Interop.Gguf.Blocks — the element encodings of tensor data, whole and in blocks of 32 */

## Purpose

Decodes and encodes the element encodings that a model archive uses for tensor data. Whole types use the exact storage codec. Block types store 32 elements with one scale, and are decoded and encoded with the same rounding as the format's reference, so that equal inputs give equal bytes.

## Interface

### Signatures

```pudu
export type Encoding = { id: Int, elements: Int, bytes: Int, dtype: DType }

export fn encodingOf(kind: GgufTensorType) -> Fallible[Encoding]
export fn kindOf(id: Int) -> Fallible[GgufTensorType]
export fn decode(kind: GgufTensorType, bytes: &Bytes) -> Fallible[Lanes]
export fn encode(kind: GgufTensorType, lanes: &Lanes) -> Fallible[Bytes]
```

`encodingOf` and `kindOf` read one const factory table keyed by the enum. Each answer is prebuilt, and no call re-derives a kind's facts.

### Algorithm

- Whole types go through the exact storage codec, element by element.
- The 8-bit block holds a half precision scale and 32 signed bytes. The scale is the largest magnitude divided by 127. Each code is `value / scale`, rounded half away from zero.
- The 4-bit block holds a half precision scale and 16 bytes. The scale is the signed value of largest magnitude divided by -8. The code is `truncate(x / scale + 8.5)`, limited to 15. Element `j` sits in the low half of byte `j`, and element `j + 16` sits in its high half.
- Every step is rounded to single precision, so the bytes equal those of the reference.

### Governance

- A block type takes elements in groups of 32. The last dimension of a tensor must be a multiple of 32.
- Values that are not finite are refused for block types.

## Linkage

- **Requires:** the tensor unit (`Kit.Tensor`)
- **Referenced by:** [[src/Kit/Interop/Gguf/Archive]]

## Negative Logic (Prohibited Paths)

- Do NOT compute a block's scale or codes in double precision.
- Do NOT derive a code from the rounded half precision scale.
- Do NOT encode a block that holds NaN or an infinity.
- Do NOT decode a byte run whose length is not a whole number of blocks.

## Edge Cases

- A block of all zeros has a zero scale. Its codes are 0 in an 8-bit block and 8 in a 4-bit block, where 8 stands for zero, and both decode to zeros.
- A tie between two codes is resolved as the reference resolves it, by the single precision value of the scale.

## Grill Log

- **Q:** Why round every step to single precision?
  **A:** Double precision picks another code at ties, and the output would differ from other writers. **Status:** RESOLVED
- **Q:** Why do codes come from the scale before it is rounded to half precision?
  **A:** The format's reference does so, and equal bytes matter more than the slightly smaller error. **Status:** RESOLVED

## Referenced by

- [[src/Kit/Interop/Gguf/Archive]]
