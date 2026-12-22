---
type: test
path: "@root/test/Kit/StorageCodecTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [test, storage, codec, safetensors, checkpoint]
---

# StorageCodecTest

> `@Test.Kit.StorageCodecTest`: exact element codecs checked against reference bytes from an independent encoder, the archive file layout on disk, and checkpoints that resume bit for bit.

## Contract

- **Codec facts:** each supported dtype encodes to its reference bytes and decodes back to the same bit patterns. NaN, signed zero, and infinities survive. A byte length that is not a multiple of the width is refused. `Complex64` and `Complex128` are refused with `UnsupportedDType`. An `Int64` or `UInt64` beyond 2^53 is refused with `CorruptArtifact`.
- **Archive facts:** a written file matches the interchange layout, which is an 8-byte little-endian header length, a space-padded header, and the data section. Tensors are located by their declared offsets when entries are reordered. Metadata and Unicode names are kept. A non-contiguous view is written. A span that disagrees with the element count, trailing bytes, and duplicate names are refused.
- **Location:** the archive files this suite writes go to the platform's temporary directory, so it runs unchanged on Linux, macOS, and Windows.
- **Resume facts:** an optimizer restored from a checkpoint continues exactly as the uninterrupted run does. Dropping the stored first and second moments breaks that match.

Each fact record is checked by a `Rules` schema, and each failure reports a named rule code.

## Grill Log

- **Q:** Why compare against bytes from an independent encoder rather than rely on round trips alone?
  **A:** A round trip can hide a symmetric error, where encode and decode agree on the wrong layout. Reference bytes fix the layout that the interchange format requires. **RESOLVED**
- **Q:** Why does the resume check compare against an uninterrupted run?
  **A:** Only a bit-for-bit match shows that no state was lost at the save point. A looser tolerance would accept a restart that quietly reset the moments. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Tensor/Storage/Codec]], [[src/Kit/Tensor/Storage/Physical]], [[src/Kit/Safetensors/Codec/Archive]], [[src/Kit/Safetensors/Codec/Binary]], [[src/Kit/Models/Checkpoint/State]], `Kit.Optim.Engine.Optimizers`
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Tensor/Storage/Codec]]
- [[src/Kit/Safetensors/Codec/Archive]]
- [[src/Kit/Safetensors/Codec/Binary]]
- [[src/Kit/Models/Checkpoint/State]]
