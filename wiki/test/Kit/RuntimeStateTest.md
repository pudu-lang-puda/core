---
type: test
path: "@root/test/Kit/RuntimeStateTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, runtime, hooks, gradient, profiler, settings]
---

# RuntimeStateTest

Qualification suite for the runtime state. It checks that each runtime setting changes only the field it names, that optimizer hooks run in the order they were given, that gradient modes and profiler ledgers behave as their names say, and that out-of-range settings are refused by name. The file holds one suite, `RuntimeState`, with one test. The test passes when a `Rules` schema accepts the collected facts: no claim is broken, and every refusal is made by name.

## Principle

Each claim is one `Claim` record with a name and a `seen` result. The result is `true` when the claim holds. It is an error when the claim cannot be run. A setting claim compares the whole settings record after one change with the expected record. It passes only when the record equals the expected one and differs from the defaults, so no other field moved.

A refusal is checked by its message. The call must fail, and its message must contain the setting that was refused. A call that is answered instead is listed as `accepted:` with its name.

## Settings

One row for each setting claim in `settings()`. Each row checks that one change gives the expected record.

| Group | Claim | Checks |
| ----- | ----- | ------ |
| Device and type | a default device | The default device becomes the accelerator at ordinal `1` |
| Device and type | a default tensor type | The default dtype becomes `Float64` and the default device becomes the accelerator |
| Threads | threads | The thread count becomes `6` |
| Threads | threads between operations | The interop thread count becomes `3` |
| Threads | started threads | The threads are marked as initialized |
| Precision and determinism | product precision | The float32 matmul precision becomes `Medium` |
| Precision and determinism | determinism that fails | Deterministic mode becomes `Error` |
| Precision and determinism | determinism that warns | Deterministic mode becomes `Warn` |
| Precision and determinism | a debug mode | The deterministic debug mode becomes `Warn` |
| Anomalies and warnings | anomaly detection | Anomaly detection is on and NaN checks are off |
| Anomalies and warnings | repeated warnings | Warnings repeat every time |
| Anomalies and warnings | flushed small values | Denormal values are flushed |
| Anomalies and warnings | a print layout | The print options become the given layout |
| Autocast | a region on the host | Host autocast is enabled |
| Autocast | a region's dtype | The autocast dtype becomes `BFloat16` |
| Autocast | a host region's dtype | The host autocast dtype becomes `Float16` |
| Autocast | an accelerator region's dtype | The accelerator autocast dtype becomes `BFloat16` |
| Autocast | a region without its cache | The autocast cache is disabled |
| Autocast | a cleared cache | The cache generation increases by one |
| Autocast | a region left once of two | Nesting falls from two to one |

## Claims

One row for each other claim in `claims()`.

| Claim | Checks |
| ----- | ------ |
| readers | Every reader answers the field it names on a record where no two fields agree by accident, and answers the defaults on the default record |
| the order of step hooks | Step hooks run in the order they were given |
| the order of snapshot hooks | Snapshot hooks run in the order they were given |
| a hook that refuses | A hook that refuses ends the step with its refusal |
| hook kinds | Each hook kind is registered as its kind |
| gradient modes | Forward-mode dual levels and their derivatives hold, and a level left unbalanced is refused |
| profiler ledgers | Profiler records and their ledgers hold |
| the host | The host answers its own settings |

## Refusals

`accepted()` runs each call below. Each call must be refused, and its message must name the setting shown.

| Call | Named in message |
| ---- | ---------------- |
| a default device with ordinal `-1` | `ordinal` |
| a default tensor type of `Int32` | `floating` |
| zero threads | `numThreads` |
| zero threads between operations | `numInteropThreads` |
| a negative print precision | `precision` |
| a print line with width `0` | `linewidth` |
| an autocast region of `Int8` | `floating` |
| a host autocast region of `Int8` | `floating` |
| an accelerator autocast region of `Int8` | `floating` |
| leaving an autocast region never entered | `nesting` |
| synchronizing with no device | `device` |
| an assertion that fails | `must hold` |
| leaving a dual level at depth zero | `depth` |
| marking a negative input dirty | `markDirty` |
| a second profiler hook of one name | `duplicate` |
| a memory sample before the start | `timestamp` |
| a repeated unique key | `duplicate` |

## Scope

- The settings, readers, and their records are in [[src/Kit/Core/Platform/RuntimeConfig]].
- The hooks and their contexts are in [[src/Kit/Optim/Engine/Hooks]].
- The gradient modes are in [[src/Kit/Autograd/Engine/ForwardAdApi]].
- The profiler ledgers are in [[src/Kit/Autograd/Check/Profiler]].
- The host and device answers are in [[src/Kit/Core/Platform/Host]] and [[src/Kit/Core/Platform/Device]].

## Grill Log

- **Q:** Why does a setting claim compare the whole record?
  **A:** A check on one field alone would pass when another field moved. Comparing the whole record with the expected one shows that the change touched only the named field. _Rejected:_ comparing only the named field. **RESOLVED**
- **Q:** Why does a hook claim append a digit to the state?
  **A:** Each hook multiplies the count by ten and adds its own digit. The final count then spells the order in which the hooks ran, so one number shows the order. _Rejected:_ a list of call names, which would need a separate recorder. **RESOLVED**
- **Q:** Why is a refusal checked by its message and not by its error kind?
  **A:** Several refusals share one kind, so the kind alone cannot tell which setting was refused. The message must name the setting, so each refusal is tied to the value that caused it. **RESOLVED**

## Referenced by

[[test/Kit/_MOC]]
