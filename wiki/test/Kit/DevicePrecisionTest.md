---
type: test
path: "@root/test/Kit/DevicePrecisionTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
grammar: "[[grammar/pudu]]"
depth_status: MODERATE
tags: [test, metal, device, precision, kernels]
---

# DevicePrecisionTest

> `@Test.Kit.DevicePrecisionTest`: qualification for device answers against the host backend at Int32, Float64, and Float32, saturated, infinite, and undefined inputs, and strict refusals.

## Contract

The suite runs three fact groups, each checked by a `Rules` schema: `agreement`, `edge`, and `strict`. Each failing line names the mode, the dtype, the case, and the values that differ.

- **Success, agreement:** every execution mode (`ReferenceSimulation`, `AccelerateAmx`, `NativeGpu`) agrees with the host backend for each operation at Int32, Float64, and Float32.
- **Success, attention bound:** attention also meets an absolute bound of 16 times the unit roundoff of its dtype, 2^-24 for Float32 and 2^-53 for Float64, besides its relative bound. Attention averages values below two in magnitude, which may cancel to almost nothing, so its error follows the inputs and not the result.
- **Success, dtype of the answer:** a Float64 or Int32 result is answered on the host kernels in binary64 and keeps its dtype. Division and real-valued functions of integers answer Float64.
- **Success, saturated and infinite inputs:** saturated values and infinite inputs produce the defined result. GELU and tanh saturate for large inputs and do not answer NaN.
- **Success, undefined inputs:** NaN inputs propagate. A maximum with a NaN operand answers NaN.
- **Failure, strict refusals:** a strict backend refuses a result dtype the device does not compute with `UnsupportedDType` (AI0201), and refuses a call the device cannot run with `UnsupportedOperation`.
- **Success, rotation in every mode:** `rope` answers in every execution mode.

## Grill Log

- **Q:** Why compare every mode with the host backend at three dtypes?
  **A:** Agreement at one dtype would hide a result whose precision depends on the mode. The three dtypes cover the integer, binary64, and binary32 paths. **RESOLVED**
- **Q:** Why check saturated and undefined inputs separately?
  **A:** Binary32 saturates and overflows earlier than binary64. Large inputs that look correct in ordinary ranges can answer NaN without this case. **RESOLVED**
- **Q:** Why check the strict refusals?
  **A:** A strict backend must never answer a result with a silently different dtype. A refusal is the only correct answer for a dtype the device does not compute. **RESOLVED**
- **Q:** Why does attention take an absolute bound besides the relative one?
  **A:** Attention averages values below two in magnitude. Their sum may cancel to almost nothing, so a relative bound on the result is tight in the wrong place: the error follows the inputs, not the result. _Rationale:_ the bound is set in units of the dtype's own rounding. _Rejected:_ widening the relative slack for all comparisons, which would hide errors in every other operation. **RESOLVED**

## Linkage

- **Requires:** [[src/Kit/Metal/Backend/Kernels]], [[src/Kit/Metal/Backend/Metal]], [[src/Kit/Metal/Backend/Bridge]]
- **Consumed by:** [[test/Kit/_MOC]]

## Referenced by

- [[test/Kit/_MOC]]
