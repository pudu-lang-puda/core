---
type: test
path: "@root/test/Kit/DeviceRowProductTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, metal, device, product, row, precision]
---

# DeviceRowProductTest

> `@Test.Kit.DeviceRowProductTest`: qualification for one-row and three-row device products by a weight, straight and transposed, in half and full precision, their error bound, the exact best column of a one-row product, shape refusals of one-row products, and the `DeviceUnavailable` refusal of a context without a device.

## Contract

With a device, the suite runs four fact groups, each checked by a `Rules` schema: `compared`, `exact`, `bounded`, `best`, and `refused`. Each failing line names the case and the values that differ. The `compared` group checks that all 24 cases ran: two precisions, two orientations, two row counts, and three sizes.

- **Success, exact products:** a product of one row and of three rows by a weight equals the exact integer result, straight and transposed, in half and full precision. The widths are `5 by 3`, `37 by 53`, and `130 by 65`, so some need row padding.
- **Success, fractional roundoff:** fractional inputs give a product within one unit roundoff (2^-11, half precision) of the binary64 sum, relative to the sum of the magnitudes of its terms.
- **Success, best column:** in half and full precision, the best column of a one-row whole-number product is the exact one, so the choice is not moved by the routine.
- **Failure, shape refusals:** a one-row product with mismatched widths is refused with `ShapeMismatch`, in half and full precision.
- **Failure, no device:** without a Metal device, the only check is that `Contexts.create` is refused with `DeviceUnavailable`.

## Grill Log

- **Q:** Why check exact integer results on padded widths?
  **A:** Row padding is where a routine reads past the logical row. An exact result on those widths shows that the padding is never summed. **RESOLVED**
- **Q:** Why check the roundoff against the sum of magnitudes?
  **A:** Cancellation can make the exact sum small while the terms are large. A bound relative to the sum of magnitudes holds for both cases. **RESOLVED**
- **Q:** Why check the best column of a one-row product?
  **A:** Decoding picks the next token from that column. A different column would change the output even when the values are close. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Metal/Backend/Context]], [[src/Kit/Metal/Backend/Bridge]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Metal/Backend/Context]]
