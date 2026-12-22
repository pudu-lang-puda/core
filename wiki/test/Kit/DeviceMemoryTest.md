---
type: test
path: "@root/test/Kit/DeviceMemoryTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, metal, device, memory, session, batch]
---

# DeviceMemoryTest

> `@Test.Kit.DeviceMemoryTest`: qualification for device memory accounting, session weight ownership, batch reads and releases, shape refusals in both precisions, short uploads, negative offsets, and the `DeviceUnavailable` refusal without a device.

## Contract

The suite runs five fact groups, each checked by a `Rules` schema: `session`, `batch`, `shape`, `upload`, and `unavailable`. Each failing line names the case and the values that differ.

- **Success, session memory after failures:** `matmulWeight` leaves the resident byte count unchanged after a failed product, and a refused upload leaves it unchanged too.
- **Success, batch reads:** a read inside an open batch (`downloadTensor`, `gatherRow`, `matmulResidentTArgmax`) returns the recorded result, and the batch remains open until `batchCommitWait`.
- **Success, batch releases:** releasing a buffer inside a batch does not submit, and the recorded work still completes.
- **Failure, shape refusals:** device operations refuse operands whose shapes differ, in full and half precision. Two shapes with the same element count are refused.
- **Success, RMS norm weight:** an RMS norm weight of shape `[1, cols]` is accepted in full and half precision.
- **Failure, short uploads:** an upload whose element count differs from its shape is refused with `ShapeMismatch`.
- **Failure, negative offsets:** `loadBf16File` refuses a negative byte offset.
- **Failure, rank:** `matmulResidentTArgmax` refuses a left operand that is not rank 2.
- **Success, session ownership:** a second upload under a held name is refused, `releaseWeight` frees one weight, and an unknown name is refused.
- **Success, unload:** `unload` releases every weight and reports the first failure when a release fails.
- **Failure, no device:** without a Metal device, every device call is refused with `DeviceUnavailable`, and no resident bytes are reported.

## Grill Log

- **Q:** Why check the resident byte count after a failed product?
  **A:** A failed product must not leave a temporary buffer counted. A count that drifts after failures would look correct on one call and fail over a session. **RESOLVED**
- **Q:** Why check that a release inside a batch does not submit?
  **A:** Recorded work keeps its buffers alive. A release that forced a submit would free a buffer the batch still reads. **RESOLVED**
- **Q:** Why check the no-device case?
  **A:** Hosts without a Metal device must refuse cleanly and never report device memory they do not hold. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Metal/Backend/Context]], [[src/Kit/Metal/Backend/Session]], [[src/Kit/Metal/Backend/Bridge]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
