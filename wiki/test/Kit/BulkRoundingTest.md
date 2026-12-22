---
type: test
path: "@root/test/Kit/BulkRoundingTest.pudu"
fidelity: Active
subsystem: "[[Qualification]]"
tags: [test, kit, precision, rounding, bulk]
---

# BulkRoundingTest

Qualification suite for the bulk rounding of lanes. For every dtype, `Rounding.roundLanes` returns the same bits as `Precision.round` applied to each lane. The file holds one suite, `BulkRounding`, whose cases run in memory. Each case collects fact records and passes when a `Rules` schema accepts them.

## Principle

The scalar rule of [[src/Kit/Core/Numeric/Precision]] is the reference. The bulk form is compared with it bit for bit, lane by lane, so the test never needs an external reference. An undefined value is compared as undefined rather than by bits, because a signalling undefined value may come back quiet.

## Checks

| Group | Check |
| ----- | ----- |
| Agreement | For every one of the fifteen dtypes, `roundLanes` equals `Precision.round` lane by lane on the same input |
| Zeros | Positive and negative zero keep their sign in every floating dtype, and an underflowing negative value gives negative zero |
| Ties | Exact halfway values between two neighbours of each floating dtype round to the even neighbour |
| Subnormals | Values below the smallest normal value of each floating dtype round onto its fixed subnormal quantum, including values that round to zero |
| Range edges | The largest finite value, values just above and below it, and the half quantum beyond it round as the scalar rule does |
| Infinities | Infinities of both signs stay infinite in every floating dtype |
| Undefined | Undefined lanes compare as undefined in floating dtypes. Whole dtypes give zero and Bool gives one |
| Generated | Bit patterns generated from a fixed seed, covering all exponents and both signs, agree with the scalar rule |
| Lengths | Every check runs at lengths below the 32-lane threshold and at lengths above it, so both paths are compared with the same reference |

## Scope

- The bulk rules are in [[src/Kit/Core/Numeric/Rounding]].
- The scalar rule and the format table are in [[src/Kit/Core/Numeric/Precision]].
- The dtypes are in [[src/Kit/Core/Types/DType]].

## Grill Log

- **Q:** Why compare against the scalar rule rather than a platform conversion?
  **A:** The bulk form must give the scalar rule's bits for every dtype, including the dtypes the platform does not convert, such as BFloat16 and the integer modes. The scalar rule is already checked against independent references in [[test/Kit/RoundingReferenceTest]]. _Rationale:_ one reference per claim, and the bulk path is tested against the path it replaces. _Rejected:_ a second reference table, which would have to be kept in step with the scalar rule. **RESOLVED**
- **Q:** Why run each check at lengths on both sides of the threshold?
  **A:** The bulk path and the element path are different code, chosen by length. A check that ran only at one length would leave the other path untested. _Rationale:_ both sides of the cost boundary must give the same bits. _Rejected:_ testing only long inputs, which leaves the element path unchecked. **RESOLVED**
- **Q:** Why compare undefined lanes as undefined?
  **A:** A signalling undefined value may come back quiet, which is a permitted difference in bit patterns. Comparing bits would fail on a permitted result. _Rationale:_ the test asserts the claim the module makes and nothing stronger. _Rejected:_ comparing undefined lanes by bits. **RESOLVED**
- **Q:** Why do ties, subnormals, and range edges get their own checks?
  **A:** Those are the inputs where the splitting step can differ from the scalar rule. Random values seldom reach them. _Rationale:_ the inputs that could break agreement are fixed and named. _Rejected:_ random values alone. **RESOLVED**

## Referenced by

- [[test/Kit/_MOC]]
- [[src/Kit/Core/Numeric/Rounding]]
