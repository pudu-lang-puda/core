---
type: test
path: "@root/test/Kit/DeviceDecodeTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, metal, device, decode, attention, rope]
---

# DeviceDecodeTest

> `@Test.Kit.DeviceDecodeTest`: device decoding steps agree with separate references, the host kernels, and their own cache; exact bias, row copy, and best column; and refusals of unsupported inputs.

## Contract

Without a device, the suite checks one fact: a context is refused by name with `DeviceUnavailable`. With a device, it runs five fact groups, each checked by a `Rules` schema: `reference`, `host`, `cached`, `exact`, and `refused`. Each failing line names the case and the values that differ.

- **Success, reference:** `rotate` and `attend` agree with binary64 values computed apart from the kernel. Rotation is checked within 0.001 and attention within 0.003. The case has four query heads over two key and value heads, three rows, rotation from position 5, and a past length of zero.
- **Success, host agreement:** rotation and attention agree within 0.001 with the host kernels `Kit.Arch.Blocks.Rope` and `Kit.Arch.Blocks.Attention`. Head widths are 6 and 64, key counts are 2, 15, 16, 17, 33, and 200, and each case runs one or two query rows, so the past length is the key count less the number of rows.
- **Success, cached:** rows appended one at a time to a cache of 40 rows answer what one whole pass over 20 rows answers, within 0.001.
- **Success, exact:** bias, row copies, and argmax are exact (bound 0.0) on whole numbers. Ties resolve to the lowest column, so a row of `[9, 5, 9]` answers column 0.
- **Failure, full precision:** `rotate` refuses a full-precision buffer with `InvalidArgument`.
- **Failure, odd head width:** `rotate` refuses an odd head width with `InvalidArgument`.
- **Failure, cache length and grouping:** `attend` refuses a `kvLen` past the cache capacity with `InvalidArgument`, and heads that do not group into `kvHeads` with `InvalidArgument`.
- **Failure, shape:** `attend` refuses a narrow cache with `ShapeMismatch`, and `addBias` refuses a bias of another width with `ShapeMismatch`.
- **Failure, answer over its keys:** `attend` refuses an answer written over its keys or values with `InvalidArgument`.
- **Failure, row range:** `copyRows` and `argmaxRow` refuse a row past the end of their buffer with `InvalidArgument`.

## Grill Log

- **Q:** Why compare against binary64 values computed apart from the kernel?
  **A:** A kernel that agrees with itself or with one host path can share a fault with that path. An independent reference catches both. **RESOLVED**
- **Q:** Why check the cache step against the last row of the whole pass?
  **A:** Decoding reads only the cached rows. Equality with the whole pass shows that the cache and the causal mask select the same keys. **RESOLVED**
- **Q:** Why these key counts?
  **A:** One key, one short of a SIMD group, one full group, one past a group, two groups and a partial one, and a length past several groups cover each path that merges the running softmax. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Metal/Backend/Resident]], [[src/Kit/Metal/Backend/Context]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Metal/Backend/Resident]]
