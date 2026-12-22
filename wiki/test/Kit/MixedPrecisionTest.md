---
type: test
path: "@root/test/Kit/MixedPrecisionTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, autograd, precision, region, mixed-precision]
---

# MixedPrecisionTest

Qualification suite for lowered regions. Products inside a Float16 region round to half precision and match reference values computed separately. Reductions and exponentials of Float16 values keep their digits. Gradients arrive in each operand's own dtype. A region closes after its body, and a checkpointed block repeats in the same region. Settings open a region and a watched tape. A NaN is refused by name, and an unwatched tape answers it unchanged. The file holds one suite, `MixedPrecision`, whose cases run on small tensors built in the test. A case passes when a `Rules` schema accepts the collected facts.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds, and an error when the claim cannot be run. The reference values are written out in the test, computed apart from the package with operands and gradients rounded to half precision. A call that must be refused returns an error whose kind and message name the cause.

## Claims

| Group | Check |
| ----- | ----- |
| Products | `Structure.matmul` in a Float16 region answers a Float16 product whose values equal the reference product |
| Gradients | The loss is Float32 and equals the reference loss. The gradient of each Float32 operand has that dtype and equals the reference gradient |
| Walk | A backward walk started inside the Float16 region leaves the region open and answers the same Float32 gradient for the left operand |
| Walk | In an open Float16 region, the gradient of a Float16 row broadcast over two rows is `[2, 2]` and stays Float16 |
| Region | After its body the region is closed (`lowered` is `None`), and a matrix product outside it is Float32 |
| Reductions | `Structure.sum` and `Structure.sumAlong` over Float16 values answer 4098, and `Arith.exp` of 12 in a Float16 region is within 0.1 of 162754.79 |
| Checkpoint | A checkpointed block in a Float16 region leaves the tape unlowered, and the gradients of both Float32 operands equal the reference gradients |
| Settings | Autocast enabled opens a region of the autocast dtype, the CPU autocast setting opens a region of the CPU autocast dtype, anomaly checks with the flag set answer a watched tape, and with the flag unset they do not. The default settings open no region and no watch |
| Infinities | A backward pass of `Arith.scale` by 2 over `+inf` and `-inf` inputs answers gradients `[2, 2]` in Float32 with no refusal |
| Unwatched | On an unwatched tape the gradient of `sqrt` at zero is NaN, and no refusal is raised |

## Refusals

Each call below must be refused. A call that is accepted is listed as `accepted:` with its name, and a refusal with another kind or message is listed with the message it gave.

| Call | Error kind | Message must contain |
| ---- | ---------- | -------------------- |
| A NaN gradient of `sqrt` at input 0, reached through a square and a sum | `UndefinedResult` | `` gradient of `sqrt` at node 0 ``, `input 0` |
| A NaN made going forward by `log` of a negative input, followed by a sum | `UndefinedResult` | `` `log` at node 1 ``, `answered NaN` |
| A lowered region of `Float32` (`Tapes.lower`) | `UnsupportedDType` | `float32` |
| A lowered region of `Int8` (`Control.lowered`) | `UnsupportedDType` | `int8` |
| A cast of an `Int32` tensor to `Float16` (`Region.cast`) | `UnsupportedDType` | `int32`, `float16` |

## Scope

- The region rules are in [[src/Kit/Autograd/Ops/Region]], the tape fields and `lower` are in [[src/Kit/Autograd/Graph/Tape]], and the walk checks are in [[src/Kit/Autograd/Engine/Backward]].
- The scoped region and checkpoint behaviour are in [[src/Kit/Autograd/Engine/Control]].
- The runtime settings are in [[src/Kit/Core/Platform/RuntimeConfig]].
- The error kinds are in [[src/Kit/Core/Errors/Error]].
- Training with `mixedPrecision` is checked in [[test/Kit/TrainingTest]]. The training option is in [[src/Kit/Training/Engine/Trainer]].

## Grill Log

- **Q:** Why compare products with reference values computed separately?
  **A:** A reference computed by the code under test would share its rounding. _Rationale:_ the claim is that half precision rounding of the operands gives the expected product. _Rejected:_ comparing the lowered result with the same operation in Float32 only, which does not show the rounding. **RESOLVED**
- **Q:** Why does the NaN check on a forward value name the node position?
  **A:** A position names the operation that made the NaN, and the message can be matched against it. _Rationale:_ the first NaN in execution order is the cause. _Rejected:_ a message with the value only. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Autograd/Ops/Region]]
